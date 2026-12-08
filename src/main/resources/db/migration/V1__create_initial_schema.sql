-- V1: schema inicial, equivalente ao que o Hibernate gerava com ddl-auto=update.
-- Tabelas criadas em ordem de dependência onde a tabela referenciada vem antes de quem tem a FK.
-- Eu poderia ter deixado para colocar todas as FK no final com ALTER TABLE, mas dessa forma fica mais legível

CREATE TABLE tb_users (
    id          uuid         NOT NULL,
    name        varchar(255) NOT NULL,
    email       varchar(255) NOT NULL,
    password    varchar(255) NOT NULL,
    user_role   varchar(255) NOT NULL,
    user_status varchar(255) NOT NULL,

    CONSTRAINT tb_users_pkey PRIMARY KEY (id),
    CONSTRAINT uk_users_email UNIQUE (email),
    CONSTRAINT tb_users_user_role_check CHECK (user_role IN ('ADMIN', 'USER')),
    CONSTRAINT tb_users_user_status_check CHECK (user_status IN ('ACTIVE', 'INACTIVE'))
);

CREATE TABLE tb_condominiums (
    id                 uuid         NOT NULL,
    name               varchar(255) NOT NULL,
    address            varchar(255) NOT NULL,
    condominium_status varchar(255) NOT NULL,
    user_id            uuid         NOT NULL,

    CONSTRAINT tb_condominiums_pkey PRIMARY KEY (id),
    CONSTRAINT fk_condominiums_user FOREIGN KEY (user_id) REFERENCES tb_users (id),
    CONSTRAINT tb_condominiums_condominium_status_check CHECK (condominium_status IN ('ACTIVE', 'INACTIVE'))
);

CREATE TABLE tb_apartments (
    id               uuid         NOT NULL,
    number           varchar(255) NOT NULL,
    apartment_status varchar(255) NOT NULL,
    condominium_id   uuid         NOT NULL,

    CONSTRAINT tb_apartments_pkey PRIMARY KEY (id),
    CONSTRAINT fk_apartments_condominium FOREIGN KEY (condominium_id) REFERENCES tb_condominiums (id),
    CONSTRAINT tb_apartments_apartment_status_check CHECK (apartment_status IN ('ACTIVE', 'INACTIVE'))
);

CREATE TABLE tb_tenants (
    id            uuid         NOT NULL,
    name          varchar(255) NOT NULL,
    email         varchar(255) NOT NULL,
    phone_number  varchar(255) NOT NULL,
    cpf           varchar(255) NOT NULL,
    tenant_status varchar(255) NOT NULL,
    user_id       uuid         NOT NULL,

    CONSTRAINT tb_tenants_pkey PRIMARY KEY (id),
    CONSTRAINT fk_tenants_user FOREIGN KEY (user_id) REFERENCES tb_users (id),
    CONSTRAINT uk_tenants_user_cpf UNIQUE (user_id, cpf),
    CONSTRAINT uk_tenants_user_email UNIQUE (user_id, email),
    CONSTRAINT tb_tenants_tenant_status_check CHECK (tenant_status IN ('ACTIVE', 'INACTIVE'))
);

CREATE TABLE tb_contracts (
    id              uuid          NOT NULL,
    start_date      date          NOT NULL,
    end_date        date,
    rent_amount     numeric(38,2) NOT NULL,
    contract_status varchar(255)  NOT NULL,
    tenant_id       uuid          NOT NULL,
    apartment_id    uuid          NOT NULL,

    CONSTRAINT tb_contracts_pkey PRIMARY KEY (id),
    CONSTRAINT fk_contracts_tenant FOREIGN KEY (tenant_id) REFERENCES tb_tenants (id),
    CONSTRAINT fk_contracts_apartment FOREIGN KEY (apartment_id) REFERENCES tb_apartments (id),
    CONSTRAINT tb_contracts_contract_status_check CHECK (contract_status IN ('ACTIVE', 'FINISHED', 'CANCELED'))
);

CREATE TABLE tb_billings (
    id             uuid          NOT NULL,
    billing_month  varchar(255)  NOT NULL,
    total_amount   numeric(38,2) NOT NULL,
    billing_status varchar(255)  NOT NULL,
    contract_id    uuid          NOT NULL,

    CONSTRAINT tb_billings_pkey PRIMARY KEY (id),
    CONSTRAINT fk_billings_contract FOREIGN KEY (contract_id) REFERENCES tb_contracts (id),
    CONSTRAINT tb_billings_billing_status_check CHECK (billing_status IN ('PENDING', 'PAID'))
);
