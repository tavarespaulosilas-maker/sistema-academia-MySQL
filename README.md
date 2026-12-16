# Sistema de Academia: Modelagem e Banco de Dados com MySQL

![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?logo=mysql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![DBeaver](https://img.shields.io/badge/DBeaver-Client%20SQL-382923?logo=dbeaver&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Intermedi%C3%A1rio-lightgrey)
![InnoDB](https://img.shields.io/badge/InnoDB-ACID-success)
![Normaliza%C3%A7%C3%A3o](https://img.shields.io/badge/Normaliza%C3%A7%C3%A3o-3FN-blue)
![Licen%C3%A7a](https://img.shields.io/badge/Licen%C3%A7a-MIT-green)

Projeto de **modelagem e implementação de um banco de dados relacional** para gestão de academia: alunos, instrutores, planos, matrículas, aulas, frequência e notificações. Abrange levantamento de requisitos, modelos conceitual e lógico, normalização até a 3FN, implementação em **MySQL**, automações no banco (**trigger, eventos agendados e stored procedure**), ambiente reproduzível com **Docker** e validações com evidências.

> Todos os dados pessoais fictícios (como nomes, CPFs e telefones) utilizados neste repositório servem exclusivamente para demonstração e testes.

---

## Resumo para quem tem pouco tempo

| Item | Entrega |
|---|---|
| Banco de dados | MySQL (InnoDB), 9 tabelas e integridade referencial |
| Modelagem | Modelos conceitual e lógico, normalizados até a **3ª Forma Normal (3FN)** |
| Automação no banco | Trigger, eventos agendados e stored procedure com tratamento de erro |
| Transações | Controle transacional (`START TRANSACTION`, `COMMIT`, `ROLLBACK` / ACID) |
| Ambiente | Reproduzível via Docker Compose e também executável em MySQL local |
| Scripts e evidências | 4 scripts SQL numerados (`01` a `04`), documentação em `docs/` e capturas em `prints/` |

---

## Sumário

- [Stack e ferramentas](#stack-e-ferramentas)
- [Competências demonstradas](#competências-demonstradas)
- [Modelo de dados](#modelo-de-dados)
- [Regras de negócio automatizadas](#regras-de-negócio-automatizadas)
- [Destaques técnicos](#destaques-técnicos)
- [Como executar](#como-executar)
- [Testes e evidências](#testes-e-evidências)
- [Decisões de projeto](#decisões-de-projeto)
- [Uso de IA no projeto](#uso-de-ia-no-projeto)
- [Limitações e próximos passos](#limitações-e-próximos-passos)
- [Estrutura do repositório](#estrutura-do-repositório)
- [Autor](#autor)

   ## Stack e ferramentas
 
| Ferramenta | Papel no projeto |
|---|---|
| **MySQL 8.0** | Centro do projeto: banco relacional, motor **InnoDB** (transações, chaves estrangeiras e ACID) |
| **DBeaver** | Cliente SQL usado para executar os scripts, inspecionar tabelas, gerar o diagrama do banco real e validar os resultados |
| **Docker e Docker Compose** | Ambiente padronizado: a imagem `mysql:8.0` fixa a versão e carrega os scripts automaticamente, o que elimina o "na minha máquina funciona" |
| **brModelo** | Modelagem conceitual (DER) e lógica |
| **Git e GitHub** | Versionamento e publicação, com commits separados por etapa |
| **Claude (Anthropic) e Gemini Pro (Google)** | Assistentes de IA para apoio na escrita, na revisão e na explicação dos códigos (veja [Uso de IA no projeto](#uso-de-ia-no-projeto)) |
 ## Competências demonstradas
 
### Modelagem e teoria de banco de dados
 
| Competência | Onde aparece |
|---|---|
| Modelagem conceitual (entidades, atributos e cardinalidades) | Diagrama conceitual em `docs/` |
| Modelo lógico com chaves primárias e estrangeiras | Diagrama lógico em `docs/` e `01_criar_tabelas.sql` |
| Normalização (1FN, 2FN e 3FN) com correções documentadas | `docs/normalizacao.pdf` |
| Relacionamento N:N resolvido com tabela associativa | Tabela `Participa`, com chave primária composta |
| Dado derivado evitado | `DataNasc` em vez de `Idade`; a idade é calculada na consulta |
| Propriedades ACID | InnoDB, transações explícitas e teste de `ROLLBACK` |

 <img src="docs/modelo-conceitual.png" alt="Modelo conceitusl do Banco de Dados" width="700" />
### SQL
 
| Recurso | Exemplo no projeto |
|---|---|
| DDL com `CONSTRAINT`, `PRIMARY KEY`, `FOREIGN KEY` e `AUTO_INCREMENT` | `01_criar_tabelas.sql` |
| `ON DELETE RESTRICT` e `ON DELETE CASCADE` escolhidos por regra de negócio | Matrícula e Aula (`RESTRICT`); Frequência, Participa e Notificação (`CASCADE`) |
| `INSERT` em lote com datas relativas (`CURDATE`, `DATE_ADD`, `DATE_SUB`) | `02_dados_teste.sql` |
| `JOIN`, `LEFT JOIN` e junções de várias tabelas | Consultas C1 a C9 |
| Agregações com `COUNT`, `GROUP BY` e `ORDER BY` | Inscritos por aula, visitas por aluno |
| Subconsultas com `EXISTS` e `NOT EXISTS` | Evento de bloqueio por falta de renovação |
| `UNION ALL` combinando consultas ao `information_schema` | Verificação dos objetos criados |
| Funções de data e hora: `DATEDIFF`, `TIMESTAMPDIFF`, `TIMEDIFF`, `DATE_FORMAT` | Avisos de vencimento, idade, tempo de treino |
| Funções de texto e controle: `CONCAT`, `IF`, `GREATEST` | Mensagens de notificação e renovação |
| Transações: `START TRANSACTION`, `COMMIT` e `ROLLBACK` | Dados de teste, procedure e teste de atomicidade |
| Triggers (`AFTER UPDATE`, `OLD` e `NEW`) | `trg_aula_cancelada` |
| Eventos agendados (`CREATE EVENT`, `STARTS`) | `evt_aviso_vencimento` e `evt_bloqueio_renovacao` |
| Stored procedure com parâmetros e `EXIT HANDLER FOR SQLEXCEPTION` | `sp_renovar_matricula` |
| Consulta ao catálogo (`information_schema`) | Motor das tabelas, triggers, eventos e chaves estrangeiras |
| Scripts reexecutáveis com `DROP ... IF EXISTS` | Todos os arquivos |
 
### Engenharia e boas práticas
 
| Prática | Evidência |
|---|---|
| Ambiente reproduzível e versão de imagem fixa | `docker-compose.yml` com `mysql:8.0` |
| Scripts numerados e com cabeçalho explicando pré-requisitos | `sql/01` a `sql/04` |
| Dados de teste com IDs previsíveis | Contadores `AUTO_INCREMENT` iniciando em 1 |
| Testes com resultado esperado documentado | `04_testes.sql` |
| Dados sensíveis evitados | Forma de pagamento em vez de número de cartão |
| Documentação das decisões e das limitações | Este README e `docs/` |
 
## Modelo de dados
 
### Diagrama entidade-relacionamento
    ALUNO ||--o{ MATRICULA : realiza
    PLANO ||--o{ MATRICULA : possui
    ALUNO ||--o{ FREQUENCIA : registra
    ALUNO ||--o{ NOTIFICACAO : recebe
    ALUNO ||--o{ PARTICIPA : "se inscreve"
    AULA ||--o{ PARTICIPA : "tem inscritos"
    INSTRUTOR ||--o{ AULA : ministra
    MODALIDADE ||--o{ AULA : classifica
    
<img src="docs/modelo-logico.png" alt="Modelo Lógico do Banco de Dados" width="850" />

### Entidades
 
| Tabela | Descrição |
|---|---|
| `Aluno` | Pessoa que contrata um plano e frequenta a academia (CPF como chave) |
| `Instrutor` | Educador físico responsável pelas aulas (CPF como chave) |
| `Modalidade` | Tipo de atividade: Musculação, Spinning, Pilates, Muay Thai, Funcional |
| `Plano` | Planos comercializados, com preço, duração e tipo de acesso |
| `Aula` | Ocorrência agendada de uma modalidade, com instrutor, sala e vagas |
| `Matricula` | Vínculo de um aluno com um plano em um período, com status |
| `Frequencia` | Registro de entrada e saída do aluno |
| `Participa` | Inscrições dos alunos nas aulas (relação N:N) |
| `Notificacao` | Fila de mensagens geradas pelas regras automáticas |

### Normalização
 
O modelo atende à **1FN, 2FN e 3FN**. Correções aplicadas durante o projeto:
 
| Forma normal | Problema encontrado | Correção |
|---|---|---|
| 1FN | Modalidades modeladas como colunas (Musculação, Pilates...) | Viraram linhas de uma tabela, com um único atributo `TipoAula` |
| 1FN | Atributo `Vagas` duplicado em `Aula` | Duplicata removida |
| 3FN | `StatusMatric.` dentro de `Aluno`, repetindo o status da matrícula | Removido; o status fica só em `Matricula` |
| 3FN | `Idade` é um dado derivado | Substituída por `DataNasc`; a idade é calculada na consulta |
 
A análise completa, com as decisões conscientes, está em [`docs/normalizacao.pdf`](docs/normalizacao_sistema_academia.pdf).
 
---

## Regras de negócio automatizadas
 
As regras rodam **dentro do banco**, sem depender de uma aplicação.
 
| Regra | Objeto | Causa | Efeito |
|---|---|---|---|
| Cancelamento de aula | Trigger `trg_aula_cancelada` | O status de uma aula muda para `cancelada` | Registra uma notificação para cada aluno inscrito naquela aula |
| Aviso de vencimento | Evento `evt_aviso_vencimento` (diário) | Matrícula confirmada com 15, 7 ou 1 dia(s) para o fim | Registra uma notificação ao aluno (3 avisos por matrícula) |
| Bloqueio por falta de renovação | Evento `evt_bloqueio_renovacao` (diário) | Matrícula confirmada vencida e nenhuma outra válida | Aluno vira `inativo` e a matrícula vira `cancelada` |
| Renovação | Procedure `sp_renovar_matricula` | Chamada com `CALL` | Prorroga a `DataFim` da mesma matrícula e reativa o aluno, em transação |
 
O ciclo completo de uma matrícula fica assim:
 
```
Faltam 15, 7 e 1 dia(s)  ->  aluno é avisado
        |
        +-- renova (CALL sp_renovar_matricula)  ->  DataFim prorrogada, aluno ativo
        |
        +-- não renova                          ->  matrícula cancelada, aluno inativo
```
 
---

## Destaques técnicos
 
### Trigger: notifica só os inscritos da aula cancelada
 
```sql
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
END
```
 
A comparação `OLD.Status <> 'cancelada'` evita notificações repetidas quando uma aula já cancelada é atualizada por outro motivo.
 
### Procedure: renovação atômica e com tratamento de erro
 
```sql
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
    WHERE Id_Aluno = (SELECT fk_Aluno_Id_Aluno FROM Matricula WHERE Id_Matricula = p_id_matricula);
    COMMIT;
END
```
 
O `GREATEST(DataFim, CURDATE())` resolve dois casos: matrícula ainda válida (soma a partir do fim atual) e matrícula já vencida (soma a partir de hoje).
 
### Consulta: vagas restantes por aula
 
```sql
SELECT au.Id_Aula, mo.TipoAula AS Modalidade, au.Vagas,
       COUNT(pa.fk_Aluno_Id_Aluno) AS Inscritos,
       au.Vagas - COUNT(pa.fk_Aluno_Id_Aluno) AS VagasRestantes
FROM Aula au
JOIN Modalidade mo     ON mo.Id_Modalidade = au.fk_Modalidade_Id_Modalidade
LEFT JOIN Participa pa ON pa.fk_Aula_Id_Aula = au.Id_Aula
GROUP BY au.Id_Aula, mo.TipoAula, au.Vagas
ORDER BY au.Id_Aula;
```
 
O `LEFT JOIN` mantém no resultado as aulas ainda sem inscritos.
 
### Subconsulta correlacionada: bloqueio sem prejudicar quem já renovou
 
```sql
UPDATE Aluno a
SET a.Status = 'inativo'
WHERE a.Status = 'ativo'
  AND EXISTS (SELECT 1 FROM Matricula m
              WHERE m.fk_Aluno_Id_Aluno = a.Id_Aluno
                AND m.Status = 'confirmada' AND m.DataFim < CURDATE())
  AND NOT EXISTS (SELECT 1 FROM Matricula m
                  WHERE m.fk_Aluno_Id_Aluno = a.Id_Aluno
                    AND m.Status = 'confirmada' AND m.DataFim >= CURDATE());
```
 
O aluno só é inativado se tem matrícula vencida **e** nenhuma matrícula válida.
 
---

 ## Como executar
 
### Opção 1: Docker (recomendada)
 
Pré-requisito: Docker e Docker Compose instalados.
 
```bash
git clone https://github.com/SEU_USUARIO/sistema-academia-mysql.git
cd sistema-academia-mysql
docker compose up -d
```
 
Na primeira execução, o MySQL carrega os scripts `01`, `02` e `03` automaticamente. Para conectar no DBeaver (ou em qualquer cliente MySQL):
 
| Campo | Valor |
|---|---|
| Host | `localhost` |
| Porta | `3307` |
| Usuário | `root` |
| Senha | `root123` (somente para uso local) |
| Banco | `Academia` |
 
Em seguida, abra o `sql/04_testes.sql` no cliente e execute (no DBeaver: **Alt + X** para o script inteiro, ou **Ctrl + Enter** para um comando por vez).
 
| Comando | Para quê |
|---|---|
| `docker compose logs -f mysql` | Acompanhar a criação e ver eventuais erros |
| `docker compose down` | Parar o contêiner, mantendo os dados |
| `docker compose down -v` | Parar e apagar os dados; o próximo `up` recria tudo do zero |
 
Se o cliente exibir `Public Key Retrieval is not allowed`, defina `allowPublicKeyRetrieval=true` nas propriedades do driver.
 
### Opção 2: MySQL já instalado
 
Requisitos: MySQL 8.0 e usuário administrador (necessário para ligar o `event_scheduler`). Execute, **nesta ordem** e com o arquivo inteiro:
 
1. `sql/01_criar_tabelas.sql`
2. `sql/02_dados_teste.sql`
3. `sql/03_gatilhos_eventos.sql`
4. `sql/04_testes.sql` (opcional, altera os dados)
 
> O `01` executa `DROP DATABASE IF EXISTS Academia`. Não rode em um servidor com um banco de mesmo nome que você queira manter.
 
---

## Testes e evidências
 
O `sql/04_testes.sql` executa os testes abaixo. As datas das matrículas de teste são relativas ao dia da carga, então os cenários funcionam em qualquer data. Como os eventos rodam uma vez por dia, os testes executam o corpo de cada evento manualmente.

### Estrutura do banco
 
| Evidência | O que prova |
|---|---|
| ![A1](prints/A1_tabelas_innodb.png) | As 9 tabelas, todas em InnoDB |
| ![A2](prints/A2_objetos_criados.png) | Trigger, eventos e procedure criados |
| ![A3](prints/A3_dados_carregados.png) | Dados de teste carregados |
