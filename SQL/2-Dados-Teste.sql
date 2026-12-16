-- =====================================================================
-- SISTEMA DE ACADEMIA - 02: DADOS DE TESTE
--
-- Pré-requisito: 01_criar_tabelas.sql já executado (banco vazio, com
-- os contadores AUTO_INCREMENT em 1).
-- Como executar (DBeaver): rode com ALT + X.
--
-- Todos os CPFs e telefones são FICTÍCIOS.
-- As datas de matrícula são RELATIVAS a hoje (CURDATE), então os
-- cenários de teste funcionam em qualquer dia em que o script rodar.
--
-- Cenários preparados para o 04_testes.sql:
--   Matrícula 1 (Mariana)  vence em 15 dias -> aviso de vencimento
--   Matrícula 2 (Rafael)   vence em 7 dias  -> aviso de vencimento
--   Matrícula 3 (Juliana)  vence em 1 dia   -> aviso de vencimento
--   Matrícula 4 (Lucas)    já vencida       -> bloqueio e renovação
--   Matrícula 5 (Patrícia) cancelada        -> histórico de ex-aluna
--   Aulas 1 e 2 com alunos inscritos        -> cancelamento de aula
-- =====================================================================

USE Academia;

START TRANSACTION;

-- ---------------------------------------------------------------------
-- 1) TABELAS INDEPENDENTES
-- ---------------------------------------------------------------------

INSERT INTO Aluno (Id_Aluno, Nome, TelEmerg, TelPessoal, DataNasc, FormaPag, Status) VALUES
('52998224725', 'Mariana Alves Ribeiro',   '61993214587', '61981457236', '1997-04-18', 'pix',    'ativo'),
('11144477735', 'Rafael Gomes Cardoso',    '61998745123', '61992036581', '1990-09-02', 'cartão', 'ativo'),
('12345678909', 'Juliana Menezes Costa',   '61991472583', '61984513297', '2001-12-25', 'pix',    'ativo'),
('39053344705', 'Lucas Henrique Barbosa',  '61996385214', '61987621430', '1985-06-11', 'boleto', 'ativo'),
('16899535009', 'Patrícia Nogueira Lopes', '61995128473', '61983940615', '1993-02-07', 'cartão', 'inativo');

INSERT INTO Instrutor (Id_Instrutor, Nome, DataNasc, FormacaoAcad, Especializacao, HoraTrabalho, Status) VALUES
('45317828791', 'Diego Rocha', '1990-03-12', 'Bacharelado em Educação Física', 'Musculação', '06:00-14:00', 'ativo'),
('86288366757', 'Elisa Prado', '1992-11-30', 'Bacharelado em Educação Física', 'Pilates',    '14:00-22:00', 'ativo');

INSERT INTO Modalidade (TipoAula) VALUES
('Musculação'),   -- Id 1
('Spinning'),     -- Id 2
('Pilates'),      -- Id 3
('Muay Thai'),    -- Id 4
('Funcional');    -- Id 5

INSERT INTO Plano (Preco, Duracao, Acesso, AcessoPersonal) VALUES
(99.90,  'mensal',     'musculação',         FALSE),   -- Id 1
(249.90, 'trimestral', 'musculação + aulas', FALSE),   -- Id 2
(899.90, 'anual',      'completo',           TRUE);    -- Id 3

-- ---------------------------------------------------------------------
-- 2) TABELAS DEPENDENTES
-- ---------------------------------------------------------------------

INSERT INTO Aula (Vagas, DataHora, Sala, Status, fk_Instrutor_Id_Instrutor, fk_Modalidade_Id_Modalidade) VALUES
(15, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '19:00:00'), 'Sala 1', 'ativa', '86288366757', 3),   -- Id 1: Pilates
(20, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 2 DAY), '18:00:00'), 'Sala 2', 'ativa', '45317828791', 4),   -- Id 2: Muay Thai
(25, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 3 DAY), '07:00:00'), 'Sala 3', 'ativa', '45317828791', 2);   -- Id 3: Spinning

INSERT INTO Matricula (DataInicio, DataFim, Status, fk_Plano_Id_Plano, fk_Aluno_Id_Aluno) VALUES
(CURDATE(),                            DATE_ADD(CURDATE(), INTERVAL 15 DAY),  'confirmada', 2, '52998224725'),  -- Id 1
(CURDATE(),                            DATE_ADD(CURDATE(), INTERVAL 7 DAY),   'confirmada', 2, '11144477735'),  -- Id 2
(CURDATE(),                            DATE_ADD(CURDATE(), INTERVAL 1 DAY),   'confirmada', 3, '12345678909'),  -- Id 3
(DATE_SUB(CURDATE(), INTERVAL 31 DAY), DATE_SUB(CURDATE(), INTERVAL 1 DAY),   'confirmada', 1, '39053344705'),  -- Id 4
(DATE_SUB(CURDATE(), INTERVAL 90 DAY), DATE_SUB(CURDATE(), INTERVAL 60 DAY),  'cancelada',  1, '16899535009');  -- Id 5

INSERT INTO Frequencia (DiaFreq, HoraEntrad, HoraSaida, fk_Aluno_Id_Aluno) VALUES
(CURDATE(),                           '07:00:00', '08:30:00', '52998224725'),   -- Id 1
(CURDATE(),                           '18:00:00', '19:15:00', '12345678909'),   -- Id 2
(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '06:30:00', '07:45:00', '11144477735'),   -- Id 3
(DATE_SUB(CURDATE(), INTERVAL 2 DAY), '19:00:00', '20:30:00', '39053344705');   -- Id 4

INSERT INTO Participa (fk_Aula_Id_Aula, fk_Aluno_Id_Aluno) VALUES
(1, '52998224725'),   -- Mariana no Pilates
(1, '12345678909'),   -- Juliana no Pilates
(2, '11144477735'),   -- Rafael no Muay Thai
(2, '52998224725');   -- Mariana também no Muay Thai

COMMIT;

-- =====================================================================
-- VERIFICAÇÃO: contagem de linhas por tabela
-- Esperado: Aluno 5, Instrutor 2, Modalidade 5, Plano 3, Aula 3,
--           Matricula 5, Frequencia 4, Participa 4, Notificacao 0
-- =====================================================================
SELECT 'Aluno' AS Tabela, COUNT(*) AS Linhas FROM Aluno
UNION ALL SELECT 'Instrutor',   COUNT(*) FROM Instrutor
UNION ALL SELECT 'Modalidade',  COUNT(*) FROM Modalidade
UNION ALL SELECT 'Plano',       COUNT(*) FROM Plano
UNION ALL SELECT 'Aula',        COUNT(*) FROM Aula
UNION ALL SELECT 'Matricula',   COUNT(*) FROM Matricula
UNION ALL SELECT 'Frequencia',  COUNT(*) FROM Frequencia
UNION ALL SELECT 'Participa',   COUNT(*) FROM Participa
UNION ALL SELECT 'Notificacao', COUNT(*) FROM Notificacao;