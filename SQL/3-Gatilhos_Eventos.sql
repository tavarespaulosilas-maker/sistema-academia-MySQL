-- =====================================================================
-- SISTEMA DE ACADEMIA - 03: GATILHOS, EVENTOS E PROCEDURE
--
-- Pré-requisito: 01_criar_tabelas.sql executado.
-- Como executar (DBeaver): rode o arquivo inteiro com ALT + X.
--
-- Objetos criados:
--   1) trg_aula_cancelada      TRIGGER    aula cancelada -> notifica inscritos
--   2) evt_aviso_vencimento    EVENT      avisos 15, 7 e 1 dia antes do fim
--   3) evt_bloqueio_renovacao  EVENT      inativa aluno sem matrícula válida
--   4) sp_renovar_matricula    PROCEDURE  renova prorrogando a DataFim
--
-- Observações:
--   * O MySQL não envia WhatsApp/e-mail. Os objetos abaixo apenas
--     REGISTRAM mensagens na tabela Notificacao; o envio real é de um
--     sistema externo.
--   * Dentro de cada bloco BEGIN...END não há linhas em branco, para
--     que clientes SQL não quebrem o comando no meio.
--   * Se o seu cliente não aceitar DELIMITER, selecione cada bloco
--     CREATE ... END e execute com CTRL + ENTER, sem as linhas
--     DELIMITER e trocando o "END$$" por "END;".
-- =====================================================================

USE Academia;

-- Limpeza para o script poder ser executado mais de uma vez
DROP TRIGGER   IF EXISTS trg_aula_cancelada;
DROP EVENT     IF EXISTS evt_aviso_vencimento;
DROP EVENT     IF EXISTS evt_bloqueio_renovacao;
DROP PROCEDURE IF EXISTS sp_renovar_matricula;

-- Os eventos só rodam com o agendador ligado (precisa de permissão
-- de administrador, por exemplo o usuário root).
SET GLOBAL event_scheduler = ON;

DELIMITER $$

-- ---------------------------------------------------------------------
-- 1) TRIGGER: cancelamento de aula
-- Causa : o Status de uma Aula muda para 'cancelada'.
-- Efeito: gera uma notificação para cada aluno inscrito na aula
--         (tabela Participa).
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_aula_cancelada
AFTER UPDATE ON Aula
FOR EACH ROW
BEGIN
    IF NEW.Status = 'cancelada' AND OLD.Status <> 'cancelada' THEN
        INSERT INTO Notificacao (fk_Aluno_Id_Aluno, Mensagem)
        SELECT pa.fk_Aluno_Id_Aluno,
               CONCAT('A aula de ', DATE_FORMAT(NEW.DataHora, '%d/%m/%Y às %H:%i'), ' foi cancelada.')
        FROM Participa pa
        WHERE pa.fk_Aula_Id_Aula = NEW.Id_Aula;
    END IF;
END$$

-- ---------------------------------------------------------------------
-- 2) EVENT: aviso de vencimento (roda todo dia)
-- Causa : matrícula confirmada com 15, 7 ou 1 dia(s) para a DataFim.
-- Efeito: registra uma notificação para o aluno (3 avisos por matrícula).
-- ---------------------------------------------------------------------
CREATE EVENT evt_aviso_vencimento
ON SCHEDULE EVERY 1 DAY
STARTS TIMESTAMP(CURDATE() + INTERVAL 1 DAY)
DO
BEGIN
    INSERT INTO Notificacao (fk_Aluno_Id_Aluno, Mensagem)
    SELECT m.fk_Aluno_Id_Aluno,
           CONCAT('Faltam ', DATEDIFF(m.DataFim, CURDATE()),
                  IF(DATEDIFF(m.DataFim, CURDATE()) = 1, ' dia', ' dias'),
                  ' para o vencimento da sua matrícula (', DATE_FORMAT(m.DataFim, '%d/%m/%Y'),
                  '). Renove e continue treinando!')
    FROM Matricula m
    WHERE m.Status = 'confirmada'
      AND DATEDIFF(m.DataFim, CURDATE()) IN (15, 7, 1);
END$$

-- ---------------------------------------------------------------------
-- 3) EVENT: bloqueio por falta de renovação (roda todo dia)
-- Causa : matrícula confirmada já vencida e nenhuma outra válida.
-- Efeito: aluno vira 'inativo' e a matrícula vencida vira 'cancelada'.
-- A ordem importa: primeiro inativa o aluno, depois cancela a matrícula.
-- ---------------------------------------------------------------------
CREATE EVENT evt_bloqueio_renovacao
ON SCHEDULE EVERY 1 DAY
STARTS TIMESTAMP(CURDATE() + INTERVAL 1 DAY)
DO
BEGIN
    UPDATE Aluno a
    SET a.Status = 'inativo'
    WHERE a.Status = 'ativo'
      AND EXISTS (SELECT 1 FROM Matricula m
                  WHERE m.fk_Aluno_Id_Aluno = a.Id_Aluno
                    AND m.Status = 'confirmada' AND m.DataFim < CURDATE())
      AND NOT EXISTS (SELECT 1 FROM Matricula m
                      WHERE m.fk_Aluno_Id_Aluno = a.Id_Aluno
                        AND m.Status = 'confirmada' AND m.DataFim >= CURDATE());
    UPDATE Matricula
    SET Status = 'cancelada'
    WHERE Status = 'confirmada' AND DataFim < CURDATE();
END$$

-- ---------------------------------------------------------------------
-- 4) PROCEDURE: renovação de matrícula
-- Uso   : CALL sp_renovar_matricula(id_da_matricula, meses);
-- Efeito: prorroga a DataFim da MESMA matrícula (sem criar outra),
--         confirma a matrícula e reativa o aluno. Tudo em uma
--         transação: ou grava os dois UPDATEs, ou nenhum (ROLLBACK).
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_renovar_matricula(IN p_id_matricula INT, IN p_meses INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;
    START TRANSACTION;
    UPDATE Matricula
    SET DataFim = DATE_ADD(GREATEST(DataFim, CURDATE()), INTERVAL p_meses MONTH),
        Status = 'confirmada'
    WHERE Id_Matricula = p_id_matricula;
    UPDATE Aluno
    SET Status = 'ativo'
    WHERE Id_Aluno = (SELECT fk_Aluno_Id_Aluno
                      FROM Matricula
                      WHERE Id_Matricula = p_id_matricula);
    COMMIT;
END$$

DELIMITER ;

-- =====================================================================
-- VERIFICAÇÃO: deve listar 4 objetos
--   1 TRIGGER, 2 EVENT e 1 PROCEDURE
-- =====================================================================
SELECT 'TRIGGER' AS Tipo, TRIGGER_NAME AS Nome
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'Academia'
UNION ALL
SELECT 'EVENT', EVENT_NAME
FROM information_schema.EVENTS
WHERE EVENT_SCHEMA = 'Academia'
UNION ALL
SELECT 'PROCEDURE', ROUTINE_NAME
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'Academia' AND ROUTINE_TYPE = 'PROCEDURE';