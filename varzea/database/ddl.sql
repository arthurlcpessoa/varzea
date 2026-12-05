-- Várzea - Modelo Físico (DDL)
-- SGBD: PostgreSQL

DROP TABLE IF EXISTS mensagem_bot      CASCADE;
DROP TABLE IF EXISTS config_bot        CASCADE;
DROP TABLE IF EXISTS aviso             CASCADE;
DROP TABLE IF EXISTS lance             CASCADE;
DROP TABLE IF EXISTS pagamento         CASCADE;
DROP TABLE IF EXISTS inscricao         CASCADE;
DROP TABLE IF EXISTS partida           CASCADE;
DROP TABLE IF EXISTS convite           CASCADE;
DROP TABLE IF EXISTS membro_clube      CASCADE;
DROP TABLE IF EXISTS clube             CASCADE;
DROP TABLE IF EXISTS recuperacao_senha CASCADE;
DROP TABLE IF EXISTS usuario           CASCADE;

-- Usuários

CREATE TABLE usuario (
    id_usuario     VARCHAR(30)  NOT NULL,
    nome           VARCHAR(120) NOT NULL,
    apelido        VARCHAR(30),
    telefone       VARCHAR(20),
    email          VARCHAR(254) NOT NULL,
    senha_hash     VARCHAR(255) NOT NULL,
    data_cadastro  TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_usuario       PRIMARY KEY (id_usuario),
    CONSTRAINT uk_usuario_email UNIQUE (email),
    CONSTRAINT ck_usuario_email CHECK (email LIKE '%@%')
);

CREATE TABLE recuperacao_senha (
    id_recuperacao  VARCHAR(30) NOT NULL,
    id_usuario      VARCHAR(30) NOT NULL,
    token_hash      VARCHAR(64) NOT NULL,
    expira_em       TIMESTAMPTZ NOT NULL,
    usado_em        TIMESTAMPTZ,
    criado_em       TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_recuperacao_senha         PRIMARY KEY (id_recuperacao),
    CONSTRAINT uk_recuperacao_senha_token   UNIQUE (token_hash),
    CONSTRAINT fk_recuperacao_senha_usuario FOREIGN KEY (id_usuario)
        REFERENCES usuario (id_usuario)
        ON DELETE CASCADE, -- tokens não existem sem a conta
    CONSTRAINT ck_recuperacao_senha_validade CHECK (expira_em > criado_em)
);

-- Clube e Bot

CREATE TABLE clube (
    id_clube            VARCHAR(30) NOT NULL,
    nome                VARCHAR(60) NOT NULL,
    cidade              VARCHAR(60),
    uf                  VARCHAR(2),
    chave_pix           VARCHAR(77),
    nome_recebedor_pix  VARCHAR(25),
    data_criacao        TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_clube PRIMARY KEY (id_clube)
);

CREATE TABLE membro_clube (
    id_membro      VARCHAR(30) NOT NULL,
    id_clube       VARCHAR(30) NOT NULL,
    id_usuario     VARCHAR(30),
    nome           VARCHAR(120) NOT NULL,
    apelido        VARCHAR(30),
    telefone       VARCHAR(20),
    papel          VARCHAR(10) NOT NULL DEFAULT 'JOGADOR',
    posicao        VARCHAR(10),
    goleiro        BOOLEAN     NOT NULL DEFAULT FALSE,
    nivel          INTEGER     NOT NULL DEFAULT 3,
    ativo          BOOLEAN     NOT NULL DEFAULT TRUE,
    data_cadastro  TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_membro_clube          PRIMARY KEY (id_membro),
    CONSTRAINT uk_membro_clube_usuario  UNIQUE (id_clube, id_usuario),
    CONSTRAINT uk_membro_clube_telefone UNIQUE (id_clube, telefone),
    CONSTRAINT fk_membro_clube_clube    FOREIGN KEY (id_clube)
        REFERENCES clube (id_clube)
        ON DELETE CASCADE,  -- elenco pertence ao clube
    CONSTRAINT fk_membro_clube_usuario  FOREIGN KEY (id_usuario)
        REFERENCES usuario (id_usuario)
        ON DELETE SET NULL, -- mantém histórico do jogador no clube sem login
    CONSTRAINT ck_membro_clube_papel   CHECK (papel IN ('DIRETORIA','COMISSAO','JOGADOR')),
    CONSTRAINT ck_membro_clube_posicao CHECK (posicao IN ('GOLEIRO','DEFESA','MEIO','ATAQUE')),
    CONSTRAINT ck_membro_clube_nivel   CHECK (nivel BETWEEN 1 AND 5)
);

CREATE TABLE convite (
    id_convite      VARCHAR(30) NOT NULL,
    id_clube        VARCHAR(30) NOT NULL,
    codigo          VARCHAR(12) NOT NULL,
    papel           VARCHAR(10) NOT NULL DEFAULT 'JOGADOR',
    expira_em       TIMESTAMPTZ NOT NULL,
    id_criado_por   VARCHAR(30) NOT NULL,
    data_criacao    TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_convite        PRIMARY KEY (id_convite),
    CONSTRAINT uk_convite_codigo UNIQUE (codigo),
    CONSTRAINT fk_convite_clube  FOREIGN KEY (id_clube)
        REFERENCES clube (id_clube)
        ON DELETE CASCADE, -- convites dependem do clube
    CONSTRAINT fk_convite_membro FOREIGN KEY (id_criado_por)
        REFERENCES membro_clube (id_membro)
        ON DELETE CASCADE, -- remove convites ligados ao membro excluído
    CONSTRAINT ck_convite_papel  CHECK (papel IN ('DIRETORIA','COMISSAO','JOGADOR'))
);

CREATE TABLE config_bot (
    id_clube             VARCHAR(30)  NOT NULL,
    ativo                BOOLEAN      NOT NULL DEFAULT TRUE,
    grupo_whatsapp       VARCHAR(60),
    horas_convite        INTEGER      NOT NULL DEFAULT 48,
    horas_lembrete       INTEGER      NOT NULL DEFAULT 6,
    promover_espera      BOOLEAN      NOT NULL DEFAULT TRUE,
    mensagem_boas_vindas VARCHAR(500) NOT NULL
        DEFAULT 'Fala, galera! Sou a VarzIA, assistente do clube. Responda VOU para confirmar presença ou AJUDA para ver os comandos.',

    CONSTRAINT pk_config_bot       PRIMARY KEY (id_clube),
    CONSTRAINT fk_config_bot_clube FOREIGN KEY (id_clube)
        REFERENCES clube (id_clube)
        ON DELETE CASCADE, -- entidade fraca 1:1 com clube
    CONSTRAINT ck_config_bot_horas_convite  CHECK (horas_convite BETWEEN 1 AND 336),
    CONSTRAINT ck_config_bot_horas_lembrete CHECK (horas_lembrete BETWEEN 1 AND 168)
);

CREATE TABLE mensagem_bot (
    id_mensagem  VARCHAR(30) NOT NULL,
    id_clube     VARCHAR(30) NOT NULL,
    direcao      VARCHAR(3)  NOT NULL,
    telefone     VARCHAR(20) NOT NULL,
    texto        TEXT        NOT NULL,
    data_envio   TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_mensagem_bot       PRIMARY KEY (id_mensagem),
    CONSTRAINT fk_mensagem_bot_clube FOREIGN KEY (id_clube)
        REFERENCES clube (id_clube)
        ON DELETE CASCADE, -- histórico de mensagens vinculado ao clube
    CONSTRAINT ck_mensagem_bot_direcao CHECK (direcao IN ('IN','OUT'))
);

-- Partida, Inscrição e Pagamento

CREATE TABLE partida (
    id_partida           VARCHAR(30)  NOT NULL,
    id_clube             VARCHAR(30)  NOT NULL,
    titulo               VARCHAR(60)  NOT NULL,
    data_hora            TIMESTAMPTZ  NOT NULL,
    duracao_min          INTEGER      NOT NULL DEFAULT 90,
    local                VARCHAR(100) NOT NULL,
    max_jogadores        INTEGER      NOT NULL DEFAULT 20,
    preco_centavos       INTEGER      NOT NULL DEFAULT 0,
    observacoes          TEXT,
    status               VARCHAR(10)  NOT NULL DEFAULT 'SCHEDULED',
    tempo_decorrido_seg  INTEGER      NOT NULL DEFAULT 0,
    rodando_desde        TIMESTAMPTZ,
    periodo              INTEGER      NOT NULL DEFAULT 1,
    data_criacao         TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao     TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_partida       PRIMARY KEY (id_partida),
    CONSTRAINT fk_partida_clube FOREIGN KEY (id_clube)
        REFERENCES clube (id_clube)
        ON DELETE RESTRICT, -- impede excluir clube com histórico de partidas
    CONSTRAINT ck_partida_duracao CHECK (duracao_min BETWEEN 10 AND 300),
    CONSTRAINT ck_partida_vagas   CHECK (max_jogadores BETWEEN 2 AND 100),
    CONSTRAINT ck_partida_preco   CHECK (preco_centavos BETWEEN 0 AND 100000),
    CONSTRAINT ck_partida_status  CHECK (status IN ('SCHEDULED','LIVE','FINISHED','CANCELED')),
    CONSTRAINT ck_partida_tempo   CHECK (tempo_decorrido_seg >= 0),
    CONSTRAINT ck_partida_periodo CHECK (periodo >= 1)
);

CREATE TABLE inscricao (
    id_inscricao      VARCHAR(30) NOT NULL,
    id_partida        VARCHAR(30) NOT NULL,
    id_membro         VARCHAR(30) NOT NULL,
    status_presenca   VARCHAR(10) NOT NULL DEFAULT 'PENDING',
    status_pagamento  VARCHAR(10) NOT NULL DEFAULT 'PENDING',
    equipe            CHAR(1),
    confirmado_em     TIMESTAMPTZ,
    data_criacao      TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao  TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_inscricao                PRIMARY KEY (id_inscricao),
    CONSTRAINT uk_inscricao_partida_membro UNIQUE (id_partida, id_membro),
    CONSTRAINT fk_inscricao_partida FOREIGN KEY (id_partida)
        REFERENCES partida (id_partida)
        ON DELETE RESTRICT, -- partida com lista deve ser cancelada por status
    CONSTRAINT fk_inscricao_membro  FOREIGN KEY (id_membro)
        REFERENCES membro_clube (id_membro)
        ON DELETE RESTRICT, -- membro com histórico usa remoção lógica (ativo = FALSE)
    CONSTRAINT ck_inscricao_presenca  CHECK (status_presenca  IN ('CONFIRMED','PENDING','DECLINED','WAITLIST')),
    CONSTRAINT ck_inscricao_pagamento CHECK (status_pagamento IN ('PENDING','PAID','EXEMPT')),
    CONSTRAINT ck_inscricao_equipe    CHECK (equipe IN ('A','B'))
);

CREATE TABLE pagamento (
    id_pagamento     VARCHAR(30) NOT NULL,
    id_inscricao     VARCHAR(30) NOT NULL,
    valor_centavos   INTEGER     NOT NULL,
    txid             VARCHAR(35) NOT NULL,
    pix_copia_cola   TEXT,
    status           VARCHAR(10) NOT NULL DEFAULT 'PENDING',
    provedor         VARCHAR(20) NOT NULL,
    id_conferido_por VARCHAR(30),
    conferido_em     TIMESTAMPTZ,
    data_criacao     TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_pagamento      PRIMARY KEY (id_pagamento),
    CONSTRAINT uk_pagamento_txid UNIQUE (txid),
    CONSTRAINT fk_pagamento_inscricao FOREIGN KEY (id_inscricao)
        REFERENCES inscricao (id_inscricao)
        ON DELETE RESTRICT, -- preserva auditoria financeira
    CONSTRAINT fk_pagamento_membro    FOREIGN KEY (id_conferido_por)
        REFERENCES membro_clube (id_membro)
        ON DELETE SET NULL, -- mantém registro mesmo se o conferente sair
    CONSTRAINT ck_pagamento_valor     CHECK (valor_centavos > 0),
    CONSTRAINT ck_pagamento_status    CHECK (status IN ('PENDING','CONFIRMED','CANCELED')),
    CONSTRAINT ck_pagamento_conferido CHECK (status <> 'CONFIRMED' OR conferido_em IS NOT NULL)
);

-- Jogo ao Vivo e Avisos

CREATE TABLE lance (
    id_lance        VARCHAR(30) NOT NULL,
    id_partida      VARCHAR(30) NOT NULL,
    tipo            VARCHAR(10) NOT NULL DEFAULT 'GOAL',
    equipe          CHAR(1)     NOT NULL,
    id_autor        VARCHAR(30),
    id_assistente   VARCHAR(30),
    segundo         INTEGER     NOT NULL,
    data_criacao    TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_lance         PRIMARY KEY (id_lance),
    CONSTRAINT fk_lance_partida FOREIGN KEY (id_partida)
        REFERENCES partida (id_partida)
        ON DELETE CASCADE,  -- lances pertencem à partida
    CONSTRAINT fk_lance_autor   FOREIGN KEY (id_autor)
        REFERENCES membro_clube (id_membro)
        ON DELETE SET NULL, -- preserva placar sem vínculo do jogador
    CONSTRAINT fk_lance_assistente FOREIGN KEY (id_assistente)
        REFERENCES membro_clube (id_membro)
        ON DELETE SET NULL,
    CONSTRAINT ck_lance_tipo        CHECK (tipo IN ('GOAL')),
    CONSTRAINT ck_lance_equipe      CHECK (equipe IN ('A','B')),
    CONSTRAINT ck_lance_segundo     CHECK (segundo >= 0),
    CONSTRAINT ck_lance_assistencia CHECK (id_assistente <> id_autor)
);

CREATE TABLE aviso (
    id_aviso      VARCHAR(30)   NOT NULL,
    id_clube      VARCHAR(30)   NOT NULL,
    id_partida    VARCHAR(30),
    id_autor      VARCHAR(30)   NOT NULL,
    texto         VARCHAR(1000) NOT NULL,
    data_criacao  TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_aviso         PRIMARY KEY (id_aviso),
    CONSTRAINT fk_aviso_clube   FOREIGN KEY (id_clube)
        REFERENCES clube (id_clube)
        ON DELETE CASCADE,
    CONSTRAINT fk_aviso_partida FOREIGN KEY (id_partida)
        REFERENCES partida (id_partida)
        ON DELETE CASCADE,
    CONSTRAINT fk_aviso_usuario FOREIGN KEY (id_autor)
        REFERENCES usuario (id_usuario)
        ON DELETE CASCADE,
    CONSTRAINT ck_aviso_texto CHECK (LENGTH(texto) > 0)
);
