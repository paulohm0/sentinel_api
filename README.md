<h1 align="center">Sentinel API</h1>

API REST para gestão de imóveis alugados: condomínios, apartamentos e inquilinos organizados num só lugar, no lugar da planilha que sempre acaba desatualizada.

Este projeto é onde estou fixando, na prática, o que aparece com mais frequência em vagas Java — segurança com JWT, containerização com docker, testes automatizados e mensageria assíncrona.

## > Funcionalidades

- Cadastro e autenticação de usuário, com login via JWT
- Cadastro de condomínios, vinculado ao usuário dono
- Cadastro de apartamentos, vinculado a um condomínio — escopado por dono, um usuário nunca acessa dado de outro
- Edição e desativação (soft delete) de condomínios e apartamentos — nada é apagado de verdade, o dono continua vendo o que desativou
- Documentação interativa da API via Swagger/OpenAPI

## > Arquitetura

Organizado por módulo de domínio, cada um em camadas:

```
src/main/java/paulodev/sentinel_api/
  config/security/   # JWT, Spring Security, filtro de autenticação
  exception/         # Exceções de negócio por domínio + tratamento centralizado
  modules/
    <dominio>/
      entity/           # Entidade JPA
      repository/       # Spring Data JPA, com escopo por dono do recurso
      service/          # Regra de negócio
      controller/       # Endpoints REST
      dto/              # Request/response em record
      documentation/    # Interface Swagger, separada do controller
```

## > Database Schema

<details>
<summary>Ver diagrama Entidade-Relacionamento do banco</summary>

```mermaid
erDiagram
    tb_users ||--o{ tb_condominiums : "possui"
    tb_users ||--o{ tb_tenants : "cadastra"
    tb_condominiums ||--o{ tb_apartments : "contém"
    tb_apartments ||--o{ tb_contracts : "é alugado em"
    tb_tenants ||--o{ tb_contracts : "assina"
    tb_contracts ||--o{ tb_billings : "gera"

    tb_users {
        uuid id PK
        varchar name
        varchar email UK
        varchar password
        varchar user_role "ADMIN | USER"
        varchar user_status "ACTIVE | INACTIVE"
    }

    tb_condominiums {
        uuid id PK
        varchar name
        varchar address
        varchar condominium_status "ACTIVE | INACTIVE"
        uuid user_id FK
    }

    tb_apartments {
        uuid id PK
        varchar number
        varchar apartment_status "ACTIVE | INACTIVE"
        uuid condominium_id FK
    }

    tb_tenants {
        uuid id PK
        varchar name
        varchar email "único por user_id"
        varchar cpf "único por user_id"
        varchar phone_number
        varchar tenant_status "ACTIVE | INACTIVE"
        uuid user_id FK
    }

    tb_contracts {
        uuid id PK
        date start_date
        date end_date "opcional"
        numeric rent_amount
        varchar contract_status "ACTIVE | FINISHED | CANCELED"
        uuid apartment_id FK
        uuid tenant_id FK
    }

    tb_billings {
        uuid id PK
        varchar billing_month
        numeric total_amount
        varchar billing_status "PENDING | PAID"
        uuid contract_id FK
    }
```

</details>

## > Tech Stack

- Java 21 / Spring Boot
- Spring Security + JWT
- Spring Data JPA / Hibernate
- PostgreSQL
- Flyway
- Docker / docker-compose
- Springdoc OpenAPI (Swagger)
- Datafaker (seed de dados fake em desenvolvimento)
- Testes com JUnit 5 · Mockito

## > Padrões e decisões técnicas

- **Escopo de dado por dono do recurso**: toda entidade que pertence a um usuário expõe uma query `findByIdAndUser`, usada em todo service que lê, edita ou desativa um recurso — impede um usuário acessar dado de outro só sabendo o UUID
- **Soft delete em todo o domínio, sem exceção**: nenhum módulo faz hard delete; "excluir" sempre vira uma flag de status na entidade, mesmo padrão repetido em usuário, condomínio e apartamento
- **Tratamento de erro centralizado**: um `@RestControllerAdvice` único, um handler por tipo de exceção, sempre devolvendo o status HTTP correto — nunca `200 OK` com erro no corpo
- **Documentação Swagger isolada**: anotações OpenAPI ficam numa interface própria (`XDocApi`), implementada pelo controller, mantendo a classe do controller limpa
- **Autenticação stateless via JWT**: filtro próprio (`SecurityFilter`) valida o token e popula o contexto de segurança a cada request, sem sessão guardada no servidor
- **Db Schema versionado com Flyway**: a estrutura do banco vive em migrations SQL (`src/main/resources/db/migration`), aplicadas em ordem e registradas na tabela `flyway_schema_history`. O Hibernate roda com `ddl-auto=validate`: só confere se as entidades batem com o banco e nunca altera nada. Toda mudança vira uma versão nova (`V2`, `V3`...).
- **Configuração por perfil, segredos fora do código**: `dev` tem valores padrão para rodar local sem configurar nada; `prod` lê banco e chave JWT só de variável de ambiente, sem padrão, e se recusa a subir se faltar alguma. Nenhum perfil é ativado por padrão, e o seeder de dados fake só existe em `dev`

## > IA no fluxo de desenvolvimento

O projeto é desenvolvido com apoio do Claude Code, de forma estruturada.

- Três subagents próprios (.claude/agents/) — um só planeja e explica (nunca escreve código), um implementa só quando eu peço explicitamente, um projeta os casos de teste antes de codar
- Um CLAUDE.md documenta as convenções reais do projeto (padrão de camada, escopo por dono, tabela de status HTTP), pra qualquer sessão nova seguir o que já existe em vez de inventar de novo
- MCP conectado ao Postgres local, pra consultar schema e dado real do banco durante o desenvolvimento
- Todo código gerado foi **revisado e entendido** antes de ser incorporado — as decisões de arquitetura e o escopo do projeto foram definidos e validados por mim

## > Testes

Cobertura de service e controller pros módulos já completos:
- **Unitários de service**: JUnit 5 + Mockito, dependências mockadas
- **Controller**: `@WebMvcTest` + MockMvc, cobrindo o caminho feliz, validação de campos e o caso de segurança "recurso de outro dono → 404" em todo endpoint escopado

```bash
./mvnw test
```

## > Como rodar o projeto

Pré-requisitos: JDK 21, Docker.

```bash
git clone https://github.com/paulohm0/sentinel_api.git
cd sentinel_api
docker-compose up -d
./mvnw spring-boot:run "-Dspring-boot.run.profiles=dev"
```

API em `http://localhost:8080`, documentação interativa em `http://localhost:8080/swagger-ui.html`.

A aplicação não tem perfil padrão: rodar sem escolher `dev` ou `prod` falha na subida, de propósito. No `dev`, banco e chave JWT já têm valores padrão para rodar localmente sem configurar nada. No `prod`, todas as variáveis listadas no [`.env.example`](.env.example) são obrigatórias.

Na primeira subida em `dev`, o Flyway cria o schema e o seeder popula o banco com dados fake. Para testar as rotas protegidas, faça login em `POST /auth/login` com o usuário de desenvolvimento `sentinel@test.com` / `123456` (role ADMIN, existe só no seed local).

## > Status do projeto

Em desenvolvimento ativo:

- ✅ Autenticação JWT e escopo de dado por dono do recurso
- ✅ CRUD completo de usuário, condomínio e apartamento, com soft delete e testes
- 🔄 Fundação: schema versionado com Flyway, perfis e segredos por variável de ambiente, testes de integração com Testcontainers, CI com GitHub Actions, API containerizada
- ⏳ Cadastro de inquilinos e contratos
- ⏳ Geração de cobrança, com processamento assíncrono via RabbitMQ
- ⏳ Observabilidade (métricas, tracing)
- ⏳ Deploy em nuvem