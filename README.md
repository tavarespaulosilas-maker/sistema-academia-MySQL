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
 
