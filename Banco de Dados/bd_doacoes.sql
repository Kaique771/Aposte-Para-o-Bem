CREATE TABLE usuarios (
    id_usuario INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    senha_hash VARCHAR(255) NOT NULL,
    data_cadastro TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status BOOLEAN NOT NULL DEFAULT TRUE
);


CREATE TABLE logins (
    id_login INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_usuario INTEGER,
    data_login TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    sucesso BOOLEAN NOT NULL,

    FOREIGN KEY (id_usuario)
        REFERENCES usuarios(id_usuario)
        ON DELETE SET NULL
);


CREATE TABLE missoes (
    id_missao INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome_missao VARCHAR(100) NOT NULL UNIQUE
);

INSERT INTO missoes (nome_missao)
VALUES
    ('Onde for mais necessário'),
    ('Alimentação'),
    ('Educação'),
    ('Acolhimento'),
    ('Roupas')
ON CONFLICT (nome_missao) DO NOTHING;


CREATE TABLE doacoes (
    id_doacao INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_usuario INTEGER NOT NULL,
    id_missao INTEGER NOT NULL,
    valor NUMERIC(10,2) NOT NULL CHECK (valor > 0),
    observacao TEXT,
    data_doacao TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status_pagamento VARCHAR(20) NOT NULL DEFAULT 'pendente'
        CHECK (status_pagamento IN (
            'pendente',
            'aprovada',
            'recusada',
            'cancelada'
        )),

    FOREIGN KEY (id_usuario)
        REFERENCES usuarios(id_usuario),

    FOREIGN KEY (id_missao)
        REFERENCES missoes(id_missao)
);

--                              ÁREA DE PAGAMENTO                              --

CREATE TABLE pagamentos (
    id_pagamento INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_doacao INTEGER NOT NULL,
    metodo_pagamento VARCHAR(30) NOT NULL
        CHECK (metodo_pagamento IN (
            'pix',
            'cartao_credito',
            'cartao_debito',
            'boleto'
        )),
    valor_pago NUMERIC(10,2) NOT NULL CHECK (valor_pago > 0),
    parcelas INTEGER NOT NULL DEFAULT 1 CHECK (parcelas >= 1 AND parcelas <= 12),
    codigo_transacao VARCHAR(150) UNIQUE,
    chave_pix_ou_linha_digitavel TEXT,
    status VARCHAR(20) NOT NULL DEFAULT 'pendente'
        CHECK (status IN (
            'pendente',
            'processando',
            'aprovado',
            'recusado',
            'cancelado',
            'estornado'
        )),
    motivo_recusa VARCHAR(255),
    data_criacao TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_confirmacao TIMESTAMPTZ,

    FOREIGN KEY (id_doacao)
        REFERENCES doacoes(id_doacao)
        ON DELETE RESTRICT
);
--                              FIM DA ÁREA DE PAGAMENTO                              --

--                         TABELA CONTATOS DO CONTATOS.HTML                           --

CREATE TABLE contatos (
    id_contato INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_usuario INTEGER,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    telefone VARCHAR(20),
    assunto VARCHAR(100) NOT NULL,
    mensagem TEXT NOT NULL,
    lido BOOLEAN NOT NULL DEFAULT FALSE,
    respondido BOOLEAN NOT NULL DEFAULT FALSE,
    data_envio TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (id_usuario)
        REFERENCES usuarios(id_usuario)
        ON DELETE SET NULL
);

--            FIM TABELA CONTATOS DO CONTATOS.HTML            --

CREATE INDEX idx_logins_usuario
    ON logins(id_usuario);

CREATE INDEX idx_doacoes_usuario
    ON doacoes(id_usuario);

CREATE INDEX idx_doacoes_missao
    ON doacoes(id_missao);

CREATE INDEX idx_doacoes_data
    ON doacoes(data_doacao);


--               INDICES PARA PERFORMANCE PAGAMENTO              --

CREATE INDEX idx_pagamentos_doacao
    ON pagamentos(id_doacao);

CREATE INDEX idx_pagamentos_status
    ON pagamentos(status);

CREATE INDEX idx_pagamentos_data_confirmacao
    ON pagamentos(data_confirmacao);

CREATE INDEX idx_contatos_usuario
    ON contatos(id_usuario);

CREATE INDEX idx_contatos_lido
    ON contatos(lido);