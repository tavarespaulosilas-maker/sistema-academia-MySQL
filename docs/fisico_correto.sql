/* Lógico Correto: */

CREATE TABLE Aula (
    Id_Aula INTERGER PRIMARY KEY,
    Vagas INTERGER,
    dataHora DATETIME,
    Sala VARCHAR(20),
    Status VARCHAR(20,
    fk_Instrutor_Id_Instrutor VARCHAR(11),
    fk_Modalidade_Id_Modalidade INTERGER
);

CREATE TABLE Aluno (
    Id_Aluno VARCHAR(11) PRIMARY KEY,
    Nome VARCHAR(255),
    TelEmerg_ VARCHAR(15),
    TelPessoal VARCHAR(15),
    DataNasc. DATE,
    FormaPag_ VARCHAR(20),
    Status VARCHAR(20)
);

CREATE TABLE Plano (
    Id_Plano INTERGER PRIMARY KEY,
    Preco DECIMAL(10,2),
    Duracao VARCHAR(20),
    Acesso VARCHAR(30),
    AcessoPersonal BOOLEAN
);

CREATE TABLE Instrutor (
    Id_Instrutor VARCHAR(11) PRIMARY KEY,
    Nome VARCHAR(255),
    Idade INTERGER,
    formacaoAcad_ VARC(100),
    Especializacao VARCHAR(100),
    horaTrabalho VARCHAR(50),
    Status VARCHAR(20)
);

CREATE TABLE Matricula (
    Id_Matricula INTERGER PRIMARY KEY,
    dataInicio DATE,
    dataFim DATE,
    status VARCHAR(20),
    fk_Plano_Id_Plano INTERGER,
    fk_Aluno_Id_Aluno VARCHAR(11)
);

CREATE TABLE Frequencia (
    Id_Frequencia INTERGER PRIMARY KEY,
    diaFreq_ DATE,
    horaEntrad_ TIME,
    horaSaida TIME,
    fk_Aluno_Id_Aluno VARCHAR(11)
);

CREATE TABLE Modalidade (
    Id_Modalidade INTERGER PRIMARY KEY,
    tipoAula VARCHAR(50)
);

CREATE TABLE Participa (
    fk_Aula_Id_Aula INTERGER,
    fk_Aluno_Id_Aluno VARCHAR(11)
);
 
ALTER TABLE Aula ADD CONSTRAINT FK_Aula_2
    FOREIGN KEY (fk_Instrutor_Id_Instrutor)
    REFERENCES Instrutor (Id_Instrutor)
    ON DELETE RESTRICT;
 
ALTER TABLE Aula ADD CONSTRAINT FK_Aula_3
    FOREIGN KEY (fk_Modalidade_Id_Modalidade)
    REFERENCES Modalidade (Id_Modalidade)
    ON DELETE CASCADE;
 
ALTER TABLE Matricula ADD CONSTRAINT FK_Matricula_2
    FOREIGN KEY (fk_Plano_Id_Plano)
    REFERENCES Plano (Id_Plano)
    ON DELETE CASCADE;
 
ALTER TABLE Matricula ADD CONSTRAINT FK_Matricula_3
    FOREIGN KEY (fk_Aluno_Id_Aluno)
    REFERENCES Aluno (Id_Aluno)
    ON DELETE RESTRICT;
 
ALTER TABLE Frequencia ADD CONSTRAINT FK_Frequencia_2
    FOREIGN KEY (fk_Aluno_Id_Aluno)
    REFERENCES Aluno (Id_Aluno)
    ON DELETE CASCADE;
 
ALTER TABLE Participa ADD CONSTRAINT FK_Participa_1
    FOREIGN KEY (fk_Aula_Id_Aula)
    REFERENCES Aula (Id_Aula)
    ON DELETE SET NULL;
 
ALTER TABLE Participa ADD CONSTRAINT FK_Participa_2
    FOREIGN KEY (fk_Aluno_Id_Aluno)
    REFERENCES Aluno (Id_Aluno)
    ON DELETE SET NULL;