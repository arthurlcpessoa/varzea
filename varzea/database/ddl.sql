-- =====================================================================
-- VÁRZEA - Avaliação 2 - Modelo Físico
-- Script DDL: criação das tabelas
-- SGBD: PostgreSQL
--
-- Este é o banco REAL do app Várzea (pasta varzea/server).
-- O app acessa estas tabelas pelo Prisma (server/prisma/schema.prisma).
--
-- Padrões usados:
--   * nomes no singular e em snake_case
--   * PK = pk_tabela | FK = fk_origem_destino | UNIQUE = uk_... | CHECK = ck_...
--   * IDs em VARCHAR(30): o app gera IDs de texto (cuid), mais seguros na URL
--     do que números sequenciais (ninguém adivinha o ID de outro clube)
--   * dinheiro em CENTAVOS (INTEGER): valor exato, sem arredondamento,
--     no mesmo formato usado pelo Pix copia e cola (ex.: 2500 = R$ 25,00)
--   * datas em TIMESTAMPTZ (com fuso horário): o servidor do app grava em UTC e
--     cada pessoa vê no seu horário local, sem diferença de horas
--   * os valores dos CHECKs (status, papéis...) são os mesmos usados no código
-- =====================================================================


-- Apaga as tabelas (se existirem) para poder rodar o script várias vezes.
-- Ordem inversa: primeiro quem depende, depois de quem se depende.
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


-- =====================================================================
-- 1. USUÁRIOS
-- =====================================================================

-- Conta de acesso ao app (login com e-mail e senha).
CREATE TABLE usuario (
    id_usuario     VARCHAR(30)  NOT NULL,
    nome           VARCHAR(120) NOT NULL,
    apelido        VARCHAR(30),
    telefone       VARCHAR(20),
    email          VARCHAR(254) NOT NULL,
    senha_hash     VARCHAR(255) NOT NULL,   -- senha criptografada (bcrypt), nunca a senha pura
    data_cadastro  TIMESTAMPTZ    NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_usuario       PRIMARY KEY (id_usuario),
    CONSTRAINT uk_usuario_email UNIQUE (email),
    CONSTRAINT ck_usuario_email CHECK (email LIKE '%@%')
);

-- Token de "Esqueci minha senha". Guardamos só o hash do token.
CREATE TABLE recuperacao_senha (
    id_recuperacao  VARCHAR(30) NOT NULL,
    id_usuario      VARCHAR(30) NOT NULL,
    token_hash      VARCHAR(64) NOT NULL,
    expira_em       TIMESTAMPTZ   NOT NULL,
    usado_em        TIMESTAMPTZ,
    criado_em       TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_recuperacao_senha         PRIMARY KEY (id_recuperacao),
    CONSTRAINT uk_recuperacao_senha_token   UNIQUE (token_hash),
    CONSTRAINT fk_recuperacao_senha_usuario FOREIGN KEY (id_usuario)
        REFERENCES usuario (id_usuario)
        ON DELETE CASCADE,  -- apagou a conta, os tokens dela somem
    CONSTRAINT ck_recuperacao_senha_validade CHECK (expira_em > criado_em)
);


-- =====================================================================
-- 2. CLUBE
-- =====================================================================

-- O clube é a "resenha" (ex.: Resenha FC).
CREATE TABLE clube (
    id_clube            VARCHAR(30) NOT NULL,
    nome                VARCHAR(60) NOT NULL,
    cidade              VARCHAR(60),
    uf                  VARCHAR(2),
    chave_pix           VARCHAR(77),   -- usada para gerar o Pix copia e cola
    nome_recebedor_pix  VARCHAR(25),   -- nome que aparece no Pix
    data_criacao        TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_clube PRIMARY KEY (id_clube)
);

-- TABELA ASSOCIATIVA (N:M) entre usuario e clube: o elenco.
-- Uma pessoa pode estar em vários clubes, com um papel diferente em cada um.
-- id_usuario é opcional: dá para cadastrar no elenco quem ainda não usa o app.
CREATE TABLE membro_clube (
    id_membro      VARCHAR(30) NOT NULL,
    id_clube       VARCHAR(30) NOT NULL,
    id_usuario     VARCHAR(30),
    nome           VARCHAR(120) NOT NULL,
    apelido        VARCHAR(30),
    telefone       VARCHAR(20),               -- é o que liga o jogador ao bot do WhatsApp
    papel          VARCHAR(10) NOT NULL DEFAULT 'JOGADOR',
    posicao        VARCHAR(10),
    goleiro        BOOLEAN     NOT NULL DEFAULT FALSE,
    nivel          INTEGER     NOT NULL DEFAULT 3,   -- nível técnico, usado no sorteio dos times
    ativo          BOOLEAN     NOT NULL DEFAULT TRUE, -- remoção lógica: sai do clube sem apagar o histórico
    data_cadastro  TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_membro_clube              PRIMARY KEY (id_membro),
    CONSTRAINT uk_membro_clube_usuario      UNIQUE (id_clube, id_usuario),  -- a mesma conta não entra 2x no clube
    CONSTRAINT uk_membro_clube_telefone     UNIQUE (id_clube, telefone),    -- o mesmo telefone não se repete no clube
    CONSTRAINT fk_membro_clube_clube        FOREIGN KEY (id_clube)
        REFERENCES clube (id_clube)
        ON DELETE CASCADE,  -- apagou o clube, o elenco some
    CONSTRAINT fk_membro_clube_usuario      FOREIGN KEY (id_usuario)
        REFERENCES usuario (id_usuario)
        ON DELETE SET NULL, -- apagou a conta (LGPD), o jogador continua no elenco e no histórico, só sem login
    CONSTRAINT ck_membro_clube_papel   CHECK (papel IN ('DIRETORIA','COMISSAO','JOGADOR')),
    CONSTRAINT ck_membro_clube_posicao CHECK (posicao IN ('GOLEIRO','DEFESA','MEIO','ATAQUE')),
    CONSTRAINT ck_membro_clube_nivel   CHECK (nivel BETWEEN 1 AND 5)
);

-- Convite para entrar no clube por código.
CREATE TABLE convite (
    id_convite      VARCHAR(30) NOT NULL,
    id_clube        VARCHAR(30) NOT NULL,
    codigo          VARCHAR(12) NOT NULL,
    papel           VARCHAR(10) NOT NULL DEFAULT 'JOGADOR',  -- papel de quem entrar pelo convite
    expira_em       TIMESTAMPTZ   NOT NULL,
    id_criado_por   VARCHAR(30) NOT NULL,
    data_criacao    TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_convite        PRIMARY KEY (id_convite),
    CONSTRAINT uk_convite_codigo UNIQUE (codigo),
    CONSTRAINT fk_convite_clube  FOREIGN KEY (id_clube)
        REFERENCES clube (id_clube)
        ON DELETE CASCADE,  -- apagou o clube, os convites perdem o sentido
    CONSTRAINT fk_convite_membro FOREIGN KEY (id_criado_por)
        REFERENCES membro_clube (id_membro)
        ON DELETE CASCADE,
    CONSTRAINT ck_convite_papel  CHECK (papel IN ('DIRETORIA','COMISSAO','JOGADOR'))
);

-- ENTIDADE FRACA (1:1 com clube): configuração do bot VarzIA.
-- Não tem identidade própria: a PK é o próprio id do clube.
CREATE TABLE config_bot (
    id_clube          VARCHAR(30) NOT NULL,
    ativo             BOOLEAN     NOT NULL DEFAULT TRUE,
    grupo_whatsapp    VARCHAR(60),
    horas_convite     INTEGER     NOT NULL DEFAULT 48,  -- quantas horas antes o bot chama para a partida
    horas_lembrete    INTEGER     NOT NULL DEFAULT 6,   -- quantas horas antes o bot cobra quem não pagou
    promover_espera   BOOLEAN     NOT NULL DEFAULT TRUE, -- libera a vaga para a lista de espera
    mensagem_boas_vindas VARCHAR(500) NOT NULL
        DEFAULT 'Fala, galera! Sou a VarzIA, assistente do clube. Responda VOU para confirmar presença ou AJUDA para ver os comandos.',

    CONSTRAINT pk_config_bot       PRIMARY KEY (id_clube),
    CONSTRAINT fk_config_bot_clube FOREIGN KEY (id_clube)
        REFERENCES clube (id_clube)
        ON DELETE CASCADE,  -- entidade fraca: some junto com o clube
    CONSTRAINT ck_config_bot_horas_convite  CHECK (horas_convite BETWEEN 1 AND 336),
    CONSTRAINT ck_config_bot_horas_lembrete CHECK (horas_lembrete BETWEEN 1 AND 168)
);

-- Histórico das mensagens trocadas pelo bot (entrada e saída).
CREATE TABLE mensagem_bot (
    id_mensagem  VARCHAR(30) NOT NULL,
    id_clube     VARCHAR(30) NOT NULL,
    direcao      VARCHAR(3)  NOT NULL,   -- IN = jogador mandou | OUT = bot respondeu
    telefone     VARCHAR(20) NOT NULL,
    texto        TEXT        NOT NULL,
    data_envio   TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_mensagem_bot       PRIMARY KEY (id_mensagem),
    CONSTRAINT fk_mensagem_bot_clube FOREIGN KEY (id_clube)
        REFERENCES clube (id_clube)
        ON DELETE CASCADE,
    CONSTRAINT ck_mensagem_bot_direcao CHECK (direcao IN ('IN','OUT'))
);


-- =====================================================================
-- 3. PARTIDA, LISTA E PAGAMENTO
-- =====================================================================

CREATE TABLE partida (
    id_partida           VARCHAR(30)  NOT NULL,
    id_clube             VARCHAR(30)  NOT NULL,
    titulo               VARCHAR(60)  NOT NULL,
    data_hora            TIMESTAMPTZ    NOT NULL,
    duracao_min          INTEGER      NOT NULL DEFAULT 90,
    local                VARCHAR(100) NOT NULL,
    max_jogadores        INTEGER      NOT NULL DEFAULT 20,
    preco_centavos       INTEGER      NOT NULL DEFAULT 0,   -- 0 = partida gratuita
    observacoes          TEXT,
    status               VARCHAR(10)  NOT NULL DEFAULT 'SCHEDULED',
    -- cronômetro da partida ao vivo
    tempo_decorrido_seg  INTEGER      NOT NULL DEFAULT 0,
    rodando_desde        TIMESTAMPTZ,
    periodo              INTEGER      NOT NULL DEFAULT 1,   -- 1º tempo, 2º tempo...
    data_criacao         TIMESTAMPTZ    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao     TIMESTAMPTZ    NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_partida       PRIMARY KEY (id_partida),
    CONSTRAINT fk_partida_clube FOREIGN KEY (id_clube)
        REFERENCES clube (id_clube)
        ON DELETE RESTRICT, -- clube com partidas não pode ser apagado (histórico)
    CONSTRAINT ck_partida_duracao CHECK (duracao_min BETWEEN 10 AND 300),
    CONSTRAINT ck_partida_vagas   CHECK (max_jogadores BETWEEN 2 AND 100),
    CONSTRAINT ck_partida_preco   CHECK (preco_centavos BETWEEN 0 AND 100000),  -- até R$ 1.000,00
    CONSTRAINT ck_partida_status  CHECK (status IN ('SCHEDULED','LIVE','FINISHED','CANCELED')),
    CONSTRAINT ck_partida_tempo   CHECK (tempo_decorrido_seg >= 0),
    CONSTRAINT ck_partida_periodo CHECK (periodo >= 1)
);

-- TABELA ASSOCIATIVA (N:M) entre membro e partida: é a "lista" da pelada.
-- Guarda a presença, o pagamento e o time (A ou B) de cada jogador na partida.
CREATE TABLE inscricao (
    id_inscricao      VARCHAR(30) NOT NULL,
    id_partida        VARCHAR(30) NOT NULL,
    id_membro         VARCHAR(30) NOT NULL,
    status_presenca   VARCHAR(10) NOT NULL DEFAULT 'PENDING',
    status_pagamento  VARCHAR(10) NOT NULL DEFAULT 'PENDING',
    equipe            CHAR(1),                 -- time A ou B, definido no sorteio
    confirmado_em     TIMESTAMPTZ,
    data_criacao      TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao  TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_inscricao                PRIMARY KEY (id_inscricao),
    CONSTRAINT uk_inscricao_partida_membro UNIQUE (id_partida, id_membro), -- ninguém entra 2x na mesma lista
    CONSTRAINT fk_inscricao_partida FOREIGN KEY (id_partida)
        REFERENCES partida (id_partida)
        ON DELETE RESTRICT, -- partida com lista não pode ser apagada (use status CANCELED)
    CONSTRAINT fk_inscricao_membro  FOREIGN KEY (id_membro)
        REFERENCES membro_clube (id_membro)
        ON DELETE RESTRICT, -- jogador com histórico não pode ser apagado (use ativo = FALSE)
    CONSTRAINT ck_inscricao_presenca  CHECK (status_presenca  IN ('CONFIRMED','PENDING','DECLINED','WAITLIST')),
    CONSTRAINT ck_inscricao_pagamento CHECK (status_pagamento IN ('PENDING','PAID','EXEMPT')),
    CONSTRAINT ck_inscricao_equipe    CHECK (equipe IN ('A','B'))
);

-- Cobranças e pagamentos de cada inscrição (1:N): um Pix pode ser
-- cancelado e gerado de novo, então a mesma vaga pode ter vários registros.
CREATE TABLE pagamento (
    id_pagamento     VARCHAR(30) NOT NULL,
    id_inscricao     VARCHAR(30) NOT NULL,
    valor_centavos   INTEGER     NOT NULL,
    txid             VARCHAR(35) NOT NULL,   -- código da transação Pix, usado na conferência
    pix_copia_cola   TEXT,
    status           VARCHAR(10) NOT NULL DEFAULT 'PENDING',
    provedor         VARCHAR(20) NOT NULL,   -- quem gerou: "manual" ou um provedor de Pix
    id_conferido_por VARCHAR(30),            -- membro que conferiu o pagamento
    conferido_em     TIMESTAMPTZ,
    data_criacao     TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_pagamento      PRIMARY KEY (id_pagamento),
    CONSTRAINT uk_pagamento_txid UNIQUE (txid),   -- o mesmo Pix não é registrado duas vezes
    CONSTRAINT fk_pagamento_inscricao FOREIGN KEY (id_inscricao)
        REFERENCES inscricao (id_inscricao)
        ON DELETE RESTRICT, -- registro financeiro nunca pode ser apagado
    CONSTRAINT fk_pagamento_membro    FOREIGN KEY (id_conferido_por)
        REFERENCES membro_clube (id_membro)
        ON DELETE SET NULL, -- se quem conferiu sair, o pagamento continua valendo
    CONSTRAINT ck_pagamento_valor     CHECK (valor_centavos > 0),
    CONSTRAINT ck_pagamento_status    CHECK (status IN ('PENDING','CONFIRMED','CANCELED')),
    CONSTRAINT ck_pagamento_conferido CHECK (status <> 'CONFIRMED' OR conferido_em IS NOT NULL) -- confirmado precisa de data
);


-- =====================================================================
-- 4. JOGO AO VIVO E COMUNICAÇÃO
-- =====================================================================

-- Lances da partida ao vivo: gols com autor e assistência.
CREATE TABLE lance (
    id_lance        VARCHAR(30) NOT NULL,
    id_partida      VARCHAR(30) NOT NULL,
    tipo            VARCHAR(10) NOT NULL DEFAULT 'GOAL',
    equipe          CHAR(1)     NOT NULL,    -- time que marcou: A ou B
    id_autor        VARCHAR(30),
    id_assistente   VARCHAR(30),
    segundo         INTEGER     NOT NULL,    -- segundo de jogo em que o lance aconteceu
    data_criacao    TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_lance         PRIMARY KEY (id_lance),
    CONSTRAINT fk_lance_partida FOREIGN KEY (id_partida)
        REFERENCES partida (id_partida)
        ON DELETE CASCADE,  -- o lance pertence à partida
    CONSTRAINT fk_lance_autor   FOREIGN KEY (id_autor)
        REFERENCES membro_clube (id_membro)
        ON DELETE SET NULL, -- o gol continua no placar mesmo se o jogador for apagado
    CONSTRAINT fk_lance_assistente FOREIGN KEY (id_assistente)
        REFERENCES membro_clube (id_membro)
        ON DELETE SET NULL,
    CONSTRAINT ck_lance_tipo        CHECK (tipo IN ('GOAL')),
    CONSTRAINT ck_lance_equipe      CHECK (equipe IN ('A','B')),
    CONSTRAINT ck_lance_segundo     CHECK (segundo >= 0),
    CONSTRAINT ck_lance_assistencia CHECK (id_assistente <> id_autor)  -- ninguém dá assistência para si mesmo
);

-- Avisos do clube e recados no mural de uma partida.
CREATE TABLE aviso (
    id_aviso      VARCHAR(30) NOT NULL,
    id_clube      VARCHAR(30) NOT NULL,
    id_partida    VARCHAR(30),             -- preenchido quando é recado de uma partida
    id_autor      VARCHAR(30) NOT NULL,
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
