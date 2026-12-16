-- =====================================================================
-- SISTEMA DE ACADEMIA - 04: TESTES E CONSULTAS DE DEMONSTRAÇÃO
--
-- Pré-requisito: 01, 02 e 03 executados, nesta ordem, em banco limpo.
-- Como executar (DBeaver):
--   * Rodar tudo:  ALT + X  (cada SELECT abre uma aba de resultado)
--   * Passo a passo: selecione um teste e use CTRL + ENTER
--
-- Os testes são sequenciais e alteram os dados. Para repetir tudo do
-- zero, execute novamente 01_criar_tabelas.sql, 02_dados_teste.sql e
-- 03_gatilhos_eventos.sql.
--
-- Os eventos agendados rodam à meia-noite. Para não esperar, os testes
-- 2 e 3 executam o CORPO de cada evento manualmente.
-- =====================================================================

USE Academia;

-- ---------------------------------------------------------------------
-- ESTADO INICIAL (print do "antes")
-- Esperado: Notificacao vazia; Aula 1 e 2 'ativa'; Lucas 'ativo'
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS NotificacoesIniciais FROM Notificacao;
SELECT Id_Aluno, Nome, Status FROM Aluno;
SELECT Id_Matricula, fk_Aluno_Id_Aluno, DataFim, Status FROM Matricula;

-- =====================================================================
-- TESTE 1: TRIGGER trg_aula_cancelada
-- Cancelar a aula 1 (Pilates) deve notificar os 2 inscritos:
-- Mariana e Juliana.
-- =====================================================================
UPDATE Aula SET Status = 'cancelada' WHERE Id_Aula = 1;

-- Esperado: 2 linhas ("A aula de dd/mm/aaaa às 19:00 foi cancelada.")
SELECT a.Nome, n.Mensagem, n.Enviada
FROM Notificacao n
JOIN Aluno a ON a.Id_Aluno = n.fk_Aluno_Id_Aluno
ORDER BY n.Id_Notificacao;

-- Voltar a aula para 'ativa' NÃO gera notificação (o gatilho só
-- dispara na mudança PARA 'cancelada'). Depois, limpa a fila.
UPDATE Aula SET Status = 'ativa' WHERE Id_Aula = 1;
DELETE FROM Notificacao;

-- =====================================================================
-- TESTE 2: EVENT evt_aviso_vencimento (corpo executado manualmente)
-- Esperado: 3 notificações
--   Mariana (faltam 15 dias), Rafael (7 dias), Juliana (1 dia)
-- =====================================================================
INSERT INTO Notificacao (fk_Aluno_Id_Aluno, Mensagem)
SELECT m.fk_Aluno_Id_Aluno,
       CONCAT('Faltam ', DATEDIFF(m.DataFim, CURDATE()),
              IF(DATEDIFF(m.DataFim, CURDATE()) = 1, ' dia', ' dias'),
              ' para o vencimento da sua matrícula (', DATE_FORMAT(m.DataFim, '%d/%m/%Y'),
              '). Renove e continue treinando!')
FROM Matricula m
WHERE m.Status = 'confirmada'
  AND DATEDIFF(m.DataFim, CURDATE()) IN (15, 7, 1);

SELECT a.Nome, n.Mensagem
FROM Notificacao n
JOIN Aluno a ON a.Id_Aluno = n.fk_Aluno_Id_Aluno
ORDER BY n.Id_Notificacao;

DELETE FROM Notificacao;

-- =====================================================================
-- TESTE 3: EVENT evt_bloqueio_renovacao (corpo executado manualmente)
-- Lucas tem a matrícula 4 vencida e nenhuma outra válida.
-- Esperado: Lucas 'inativo' e matrícula 4 'cancelada'.
-- As matrículas 1, 2 e 3 (válidas) continuam 'confirmada'.
-- A ordem importa: primeiro o aluno, depois a matrícula.
-- =====================================================================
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

SELECT Id_Aluno, Nome, Status FROM Aluno;
SELECT Id_Matricula, fk_Aluno_Id_Aluno, DataFim, Status FROM Matricula;

-- =====================================================================
-- TESTE 4: PROCEDURE sp_renovar_matricula
-- Renovar a matrícula 4 (Lucas) por 1 mês.
-- Esperado: matrícula 4 'confirmada' com DataFim = hoje + 1 mês,
--           e Lucas de volta para 'ativo'. Nenhuma matrícula nova.
-- =====================================================================
CALL sp_renovar_matricula(4, 1);

SELECT Id_Matricula, fk_Aluno_Id_Aluno, DataInicio, DataFim, Status
FROM Matricula
WHERE Id_Matricula = 4;

SELECT Id_Aluno, Nome, Status FROM Aluno WHERE Id_Aluno = '39053344705';

-- =====================================================================
-- TESTE 5: ATOMICIDADE (ACID) com ROLLBACK
-- A alteração dentro da transação é desfeita e não chega ao banco.
-- Esperado: 'inativo' dentro da transação e 'ativo' depois do ROLLBACK.
-- =====================================================================
START TRANSACTION;
UPDATE Aluno SET Status = 'inativo' WHERE Id_Aluno = '52998224725';
SELECT Nome, Status AS StatusDentroDaTransacao FROM Aluno WHERE Id_Aluno = '52998224725';
ROLLBACK;
SELECT Nome, Status AS StatusAposRollback FROM Aluno WHERE Id_Aluno = '52998224725';

-- =====================================================================
-- TESTE 6: CONSISTÊNCIA (chaves estrangeiras)
-- Estes comandos DEVEM FALHAR. Estão comentados para não interromper
-- a execução do arquivo. Descomente UM por vez e rode com CTRL + ENTER.
-- =====================================================================
 --a) Matrícula para um aluno que não existe:
 INSERT INTO Matricula (DataInicio, DataFim, Status, fk_Plano_Id_Plano, fk_Aluno_Id_Aluno)
 VALUES (CURDATE(), DATE_ADD(CURDATE(), INTERVAL 1 MONTH), 'confirmada', 1, '00000000000');
 --Erro esperado: Cannot add or update a child row: a foreign key constraint fails

-- b) Apagar um aluno que possui matrícula (ON DELETE RESTRICT):
 DELETE FROM Aluno WHERE Id_Aluno = '52998224725';
-- Erro esperado: Cannot delete or update a parent row: a foreign key constraint fails

-- =====================================================================
-- CONSULTAS DE DEMONSTRAÇÃO
-- =====================================================================

-- C1) Alunos com matrícula confirmada, plano e vencimento
SELECT a.Nome, p.Duracao AS Plano, p.Acesso, m.DataFim AS Vencimento
FROM Matricula m
JOIN Aluno a ON a.Id_Aluno = m.fk_Aluno_Id_Aluno
JOIN Plano p ON p.Id_Plano = m.fk_Plano_Id_Plano
WHERE m.Status = 'confirmada'
ORDER BY m.DataFim;

-- C2) Aulas de cada instrutor, com a modalidade
SELECT i.Nome AS Instrutor, mo.TipoAula AS Modalidade, au.DataHora, au.Sala, au.Status
FROM Aula au
JOIN Instrutor i   ON i.Id_Instrutor = au.fk_Instrutor_Id_Instrutor
JOIN Modalidade mo ON mo.Id_Modalidade = au.fk_Modalidade_Id_Modalidade
ORDER BY i.Nome, au.DataHora;

-- C3) Quantidade de alunos por aula e vagas restantes
--     (é o dado "quantidade de alunos" que foi retirado do Instrutor
--     por ser calculável a partir dos relacionamentos)
SELECT au.Id_Aula, mo.TipoAula AS Modalidade, au.Vagas,
       COUNT(pa.fk_Aluno_Id_Aluno) AS Inscritos,
       au.Vagas - COUNT(pa.fk_Aluno_Id_Aluno) AS VagasRestantes
FROM Aula au
JOIN Modalidade mo      ON mo.Id_Modalidade = au.fk_Modalidade_Id_Modalidade
LEFT JOIN Participa pa  ON pa.fk_Aula_Id_Aula = au.Id_Aula
GROUP BY au.Id_Aula, mo.TipoAula, au.Vagas
ORDER BY au.Id_Aula;

-- C4) Quantidade de alunos atendidos por cada instrutor
SELECT i.Nome AS Instrutor, COUNT(DISTINCT pa.fk_Aluno_Id_Aluno) AS AlunosAtendidos
FROM Instrutor i
LEFT JOIN Aula au      ON au.fk_Instrutor_Id_Instrutor = i.Id_Instrutor
LEFT JOIN Participa pa ON pa.fk_Aula_Id_Aula = au.Id_Aula
GROUP BY i.Nome;

-- C5) Idade calculada a partir da data de nascimento
SELECT Nome, DataNasc, TIMESTAMPDIFF(YEAR, DataNasc, CURDATE()) AS Idade
FROM Aluno
ORDER BY Nome;

-- C6) Frequência dos alunos (entrada, saída e tempo de treino)
SELECT a.Nome, f.DiaFreq, f.HoraEntrad, f.HoraSaida,
       TIMEDIFF(f.HoraSaida, f.HoraEntrad) AS TempoDeTreino
FROM Frequencia f
JOIN Aluno a ON a.Id_Aluno = f.fk_Aluno_Id_Aluno
ORDER BY f.DiaFreq DESC, a.Nome;

-- C7) Quantidade de visitas por aluno
SELECT a.Nome, COUNT(f.Id_Frequencia) AS Visitas
FROM Aluno a
LEFT JOIN Frequencia f ON f.fk_Aluno_Id_Aluno = a.Id_Aluno
GROUP BY a.Nome
ORDER BY Visitas DESC, a.Nome;

-- C8) Histórico completo de matrículas por aluno
SELECT a.Nome, m.Id_Matricula, m.DataInicio, m.DataFim, m.Status
FROM Matricula m
JOIN Aluno a ON a.Id_Aluno = m.fk_Aluno_Id_Aluno
ORDER BY a.Nome, m.DataInicio;

-- C9) Fila de notificações pendentes de envio (lida pelo sistema externo)
SELECT n.Id_Notificacao, a.Nome, a.TelPessoal, n.Mensagem, n.DataCriacao
FROM Notificacao n
JOIN Aluno a ON a.Id_Aluno = n.fk_Aluno_Id_Aluno
WHERE n.Enviada = FALSE
ORDER BY n.DataCriacao;