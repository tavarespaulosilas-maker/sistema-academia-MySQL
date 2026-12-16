-- =====================================================================
-- SISTEMA DE ACADEMIA - 01: CRIAÇÃO DO BANCO E DAS TABELAS
-- SGBD: MySQL 8+ (motor InnoDB, com suporte a transações / ACID)
--
-- Como executar (DBeaver): abra este arquivo e rode com ALT + X.
-- Ele pode ser executado quantas vezes quiser: recria o banco do zero.
-- ATENÇÃO: o DROP DATABASE abaixo apaga o banco "Academia" existente.
--
-- Ordem dos scripts do projeto:
--   01_criar_tabelas.sql          (este arquivo)
--   02_dados_teste.sql
--   03_gatilhos_eventos.sql
--   04_testes.sql
-- =====================================================================
DROP DATABASE IF EXISTS Academia;

CREATE DATABASE Academia DEFAULT CHARACTER
SET
    utf8mb4 DEFAULT COLLATE utf8mb4_0900_ai_ci;

USE Academia;

-- =====================================================================
-- TABELAS INDEPENDENTES (sem chave estrangeira)
-- =====================================================================
-- Pessoa que contrata um plano e frequenta a academia.
-- Id_Aluno = CPF (somente números), digitado no cadastro.
CREATE TABLE
    Aluno (
        Id_Aluno VARCHAR(11) NOT NULL,
        Nome VARCHAR(255) NOT NULL,
        TelEmerg VARCHAR(15),
        TelPessoal VARCHAR(15),
        DataNasc DATE,
        FormaPag VARCHAR(20), -- cartão, pix, boleto
        Status VARCHAR(20), -- ativo, inativo
        PRIMARY KEY (Id_Aluno)
    ) ENGINE = InnoDB;

-- Educador físico responsável pelas aulas.
-- Id_Instrutor = CPF (somente números), digitado no cadastro.
CREATE TABLE
    Instrutor (
        Id_Instrutor VARCHAR(11) NOT NULL,
        Nome VARCHAR(255) NOT NULL,
        DataNasc DATE,
        FormacaoAcad VARCHAR(100),
        Especializacao VARCHAR(100),
        HoraTrabalho VARCHAR(50), -- ex: 06:00-14:00
        Status VARCHAR(20), -- ativo, inativo
        PRIMARY KEY (Id_Instrutor)
    ) ENGINE = InnoDB;

-- Tipo de atividade oferecida (Musculação, Pilates, Muay Thai...).
CREATE TABLE
    Modalidade (
        Id_Modalidade INT NOT NULL AUTO_INCREMENT,
        TipoAula VARCHAR(50) NOT NULL,
        PRIMARY KEY (Id_Modalidade)
    ) ENGINE = InnoDB;

-- Planos comercializados pela academia.
CREATE TABLE
    Plano (
        Id_Plano INT NOT NULL AUTO_INCREMENT,
        Preco DECIMAL(10, 2),
        Duracao VARCHAR(20), -- mensal, trimestral, anual
        Acesso VARCHAR(30), -- musculação, musculação + aulas, completo
        AcessoPersonal BOOLEAN,
        PRIMARY KEY (Id_Plano)
    ) ENGINE = InnoDB;

-- =====================================================================
-- TABELAS DEPENDENTES (com chave estrangeira)
-- =====================================================================
-- Ocorrência agendada de uma modalidade, ministrada por um instrutor.
CREATE TABLE
    Aula (
        Id_Aula INT NOT NULL AUTO_INCREMENT,
        Vagas INT,
        DataHora DATETIME,
        Sala VARCHAR(20),
        Status VARCHAR(20), -- ativa, cancelada
        fk_Instrutor_Id_Instrutor VARCHAR(11) NOT NULL,
        fk_Modalidade_Id_Modalidade INT NOT NULL,
        PRIMARY KEY (Id_Aula),
        CONSTRAINT FK_Aula_Instrutor FOREIGN KEY (fk_Instrutor_Id_Instrutor) REFERENCES Instrutor (Id_Instrutor) ON DELETE RESTRICT,
        CONSTRAINT FK_Aula_Modalidade FOREIGN KEY (fk_Modalidade_Id_Modalidade) REFERENCES Modalidade (Id_Modalidade) ON DELETE RESTRICT
    ) ENGINE = InnoDB;

-- Vínculo de um aluno com um plano em um período.
CREATE TABLE
    Matricula (
        Id_Matricula INT NOT NULL AUTO_INCREMENT,
        DataInicio DATE,
        DataFim DATE,
        Status VARCHAR(20), -- confirmada, provável, cancelada
        fk_Plano_Id_Plano INT NOT NULL,
        fk_Aluno_Id_Aluno VARCHAR(11) NOT NULL,
        PRIMARY KEY (Id_Matricula),
        CONSTRAINT FK_Matricula_Plano FOREIGN KEY (fk_Plano_Id_Plano) REFERENCES Plano (Id_Plano) ON DELETE RESTRICT,
        CONSTRAINT FK_Matricula_Aluno FOREIGN KEY (fk_Aluno_Id_Aluno) REFERENCES Aluno (Id_Aluno) ON DELETE RESTRICT
    ) ENGINE = InnoDB;

-- Registro de entrada e saída do aluno na academia.
CREATE TABLE
    Frequencia (
        Id_Frequencia INT NOT NULL AUTO_INCREMENT,
        DiaFreq DATE,
        HoraEntrad TIME,
        HoraSaida TIME,
        fk_Aluno_Id_Aluno VARCHAR(11) NOT NULL,
        PRIMARY KEY (Id_Frequencia),
        CONSTRAINT FK_Frequencia_Aluno FOREIGN KEY (fk_Aluno_Id_Aluno) REFERENCES Aluno (Id_Aluno) ON DELETE CASCADE
    ) ENGINE = InnoDB;

-- Tabela associativa da relação N:N entre Aluno e Aula (inscrições).
CREATE TABLE
    Participa (
        fk_Aula_Id_Aula INT NOT NULL,
        fk_Aluno_Id_Aluno VARCHAR(11) NOT NULL,
        PRIMARY KEY (fk_Aula_Id_Aula, fk_Aluno_Id_Aluno),
        CONSTRAINT FK_Participa_Aula FOREIGN KEY (fk_Aula_Id_Aula) REFERENCES Aula (Id_Aula) ON DELETE CASCADE,
        CONSTRAINT FK_Participa_Aluno FOREIGN KEY (fk_Aluno_Id_Aluno) REFERENCES Aluno (Id_Aluno) ON DELETE CASCADE
    ) ENGINE = InnoDB;

-- Fila de mensagens geradas pelos gatilhos e eventos.
-- O envio real (WhatsApp/e-mail) é responsabilidade de um sistema externo.
CREATE TABLE
    Notificacao (
        Id_Notificacao INT NOT NULL AUTO_INCREMENT,
        fk_Aluno_Id_Aluno VARCHAR(11) NOT NULL,
        Mensagem VARCHAR(255) NOT NULL,
        DataCriacao DATETIME DEFAULT CURRENT_TIMESTAMP,
        Enviada BOOLEAN DEFAULT FALSE,
        PRIMARY KEY (Id_Notificacao),
        CONSTRAINT FK_Notificacao_Aluno FOREIGN KEY (fk_Aluno_Id_Aluno) REFERENCES Aluno (Id_Aluno) ON DELETE CASCADE
    ) ENGINE = InnoDB;
    