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
