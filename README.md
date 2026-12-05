# ⚽ Várzea

> **Pelada cheia e paga, sem correr atrás de ninguém.**  
> Plataforma de gestão de futebol amador com painel web e assistente no WhatsApp (**VarzIA**).  
> *Equipe 5 · Sistemas de Informação · CESAR School · 2026.2*

---

## 📖 Sobre o Projeto

A **Várzea** é uma plataforma criada para tirar do organizador de futebol amador ("pelada") todo o trabalho manual que se repete toda semana: montar lista no WhatsApp, cobrar cada jogador, conferir comprovantes de Pix um por um, sortear times e registrar o jogo.

O sistema combina um **painel web responsivo** (celular, tablet e computador) com a **VarzIA**, assistente que interage com os jogadores diretamente pelo WhatsApp, garantindo lista fechada, controle financeiro transparente e histórico completo de partidas e estatísticas.

---

## 🎯 Problema

Em pesquisa de descoberta realizada pela equipe com **77 participantes** (sendo **33 organizadores** de peladas fixas), ficaram claras as principais dores de quem organiza e de quem joga:

### Para quem organiza
* **76%** sofrem com jogadores que confirmam presença e desistem na véspera — a dor mais citada;
* **91%** controlam os pagamentos manualmente (na conversa do WhatsApp, no extrato bancário ou em planilhas);
* **59%** já precisaram tirar dinheiro do próprio bolso para cobrir faltas ou calotes.

### Para quem joga
* **47%** se incomodam com falta de jogadores na hora do jogo;
* **44%** reclamam de times mal divididos e desequilibrados;
* **42%** muitas vezes nem sabem com antecedência se a pelada vai acontecer.

---

## 💡 Solução

A Várzea integra todo o fluxo da pelada em um único ecossistema, do convite ao placar final:

1. **VarzIA no WhatsApp** — convida o elenco, organiza a lista de presença, envia cobranças e libera vagas automaticamente para a lista de espera.
2. **Pix integrado à lista** — gera um Pix copia e cola individual por jogador (`BR Code` padrão Banco Central) com identificador único (`txid`) para facilitar a conferência.
3. **Sistema Várzea** — sorteia times equilibrados por goleiro, posição e nível técnico, acompanha o jogo ao vivo com cronômetro e placar em tempo real e registra estatísticas no histórico do clube.

---

## ✨ Principais Funcionalidades

### 🏟️ Gestão de Clubes, Elenco e Permissões
Criação de um ou mais clubes por conta, entrada por código/link de convite, cadastro de jogadores com ou sem conta no aplicativo e controle de acesso por papel em cada clube (**Diretoria**, **Comissão Técnica** e **Jogador**), com isolamento total de dados entre clubes e privacidade de telefone/nível técnico.

### 📋 Partidas e Lista de Espera Automática
Agendamento, edição e cancelamento de partidas com limite de vagas, duração e valor em centavos. Quando a lista lota, novos interessados entram na fila de espera e são promovidos automaticamente se alguém desistir.

### 💸 Cobrança Pix e Painel Financeiro
Geração automática de **Pix copia e cola** (padrão EMV/CRC16 do Banco Central) a partir da chave Pix do clube, controle de status por jogador (`Pendente`, `Pago`, `Isento`), conferência com registro de auditoria e painel consolidado de valores recebidos e pendentes.

### ⚖️ Sorteio Equilibrado de Times
Algoritmo de divisão que separa goleiros primeiro, distribui jogadores por posição (defesa, meio e ataque) e equilibra a soma do nível técnico (1 a 5) entre Time A e Time B, além de permitir ajustes manuais.

### ⏱️ Jogo ao Vivo em Tempo Real
Cronômetro sincronizado com o servidor (iniciar, pausar, virar período e encerrar), registro de gols com autor e assistência, e atualização automática da tela para quem acompanha a partida via **Server-Sent Events (SSE)**.

### 📊 Estatísticas e Comunicação
Ranking de artilharia, assistências, número de partidas e placares encerrados calculados diretamente dos lances registrados, além de avisos gerais do clube e mural exclusivo por partida.

### 🤖 Assistente VarzIA (WhatsApp)
Motor de comandos independente de provedor com simulador integrado no painel e endpoint de webhook (`POST /api/bot/webhook/:clubId`). Comandos disponíveis:

| Comando | Ação |
| --- | --- |
| `VOU` | Confirma presença na próxima partida ou coloca na lista de espera |
| `NÃO VOU` | Registra desistência e promove o próximo da fila de espera |
| `PIX` | Gera e envia o Pix copia e cola da vaga confirmada |
| `LISTA` | Exibe os jogadores confirmados e a ocupação das vagas |
| `PARTIDA` | Informa data, horário, local, valor e vagas disponíveis |

> **Estado atual do MVP:** todas as funcionalidades acima rodam de ponta a ponta com persistência real em PostgreSQL. A integração com WhatsApp opera em modo simulado (via painel/webhook) e a conferência de Pix é manual — as interfaces `WhatsAppProvider` e `PixProvider` já estão desacopladas para plugar provedores oficiais na etapa de validação.

---

## 🏗️ Arquitetura e Banco de Dados

O repositório é estruturado em **npm workspaces** (`varzea/server` e `varzea/web`), unificados em produção em um único serviço Node.js/Express que expõe a API REST em `/api` e entrega o painel React compilado.

### Banco de Dados Relacional (PostgreSQL)
O modelo físico possui **12 tabelas** definidas integralmente em `varzea/database/ddl.sql` (com 12 PKs, 18 FKs com políticas `RESTRICT`, `CASCADE` e `SET NULL`, 7 `UNIQUE`, 26 `CHECK` e 78 colunas `NOT NULL`), acessadas pela API via **Prisma ORM** (`@map`/`@@map`):

| Módulo | Tabelas | Responsabilidade |
| --- | --- | --- |
| **Acesso** | `usuario`, `recuperacao_senha` | Contas com hash `bcrypt` e tokens de redefinição de senha |
| **Clube e Bot** | `clube`, `membro_clube`, `convite`, `config_bot`, `mensagem_bot` | Clubes, elenco N:M com remoção lógica (`ativo`), convites, entidade fraca 1:1 do bot e histórico de mensagens |
| **Partida e Financeiro** | `partida`, `inscricao`, `pagamento` | Jogos, lista N:M (presença, pagamento e equipe) e cobranças Pix 1:N protegidas por `ON DELETE RESTRICT` |
| **Jogo e Mural** | `lance`, `aviso` | Gols/assistências (base para placar e estatísticas derivadas) e recados do clube/partida |

### Estrutura do Repositório

```text
varzea/
├── database/
│   ├── ddl.sql              # Estrutura física das 12 tabelas e constraints
│   └── seed_dml.sql         # Carga inicial de dados de demonstração
├── server/
│   ├── prisma/schema.prisma # Mapeamento Prisma para o modelo físico
│   ├── src/
│   │   ├── routes/          # Rotas de autenticação, clubes, partidas e bot
│   │   ├── services/        # Presença, pagamentos, Pix BR Code, sorteio, bot e SSE
│   │   ├── middleware/      # Autenticação JWT e autorização por papel
│   │   └── lib/             # Regras de domínio, segurança e tratamento HTTP
│   └── test/                # Testes automatizados (Vitest + Supertest)
├── web/
│   └── src/
│       ├── pages/           # Telas do painel (início, partidas, ao vivo, clube, bot, perfil)
│       ├── components/      # Shell responsivo, onboarding e componentes de UI
│       └── lib/             # Cliente HTTP, contexto de sessão e formatação
├── db.Dockerfile            # Imagem PostgreSQL 17 com inicialização automática do banco
├── app.Dockerfile           # Imagem multi-stage Node.js 22 (API + painel compilado)
└── docker-compose.yml       # Orquestração da aplicação e banco com volume persistente
```

---

## 🛠️ Tecnologias Utilizadas

### Backend
* **Node.js 22 & TypeScript**: Ambiente de execução e tipagem estática da API.
* **Express 5**: Framework HTTP para as rotas REST, SSE e entrega do frontend em produção.
* **Prisma ORM**: Acesso tipado ao banco relacional mapeado sobre o `ddl.sql`.
* **PostgreSQL 17**: SGBD relacional com integridade referencial e regras de domínio no banco.
* **Zod, JWT, bcryptjs & Helmet**: Validação de payloads, autenticação por token, hash de senhas e cabeçalhos de segurança.
* **Vitest & Supertest**: Suíte de testes unitários e de integração da API.

### Frontend
* **React 19 & TypeScript**: Construção da interface reativa e tipada.
* **Vite**: Ferramenta de desenvolvimento e empacotamento de alta performance.
* **Tailwind CSS v4**: Estilização responsiva para mobile, tablet e desktop.
* **React Router v7**: Navegação e proteção de rotas por autenticação e permissão.

### Infraestrutura e Colaboração
* **Docker & Docker Compose**: Containerização da aplicação e do banco com persistência em volume nomeado (`jnog01/varzea-app:1.0` e `jnog01/varzea-db:1.0`).
* **GitHub**: Versionamento de código e integração da equipe.
* **Figma & Canva**: Prototipação da interface e materiais de apresentação.

---

## 👥 Equipe

Nossa equipe é composta por **8 integrantes** divididos em **3 frentes**:

### 📋 Produto e Gestão
* **Júlio Sales** — Product Owner
* **Roberto Figueiroa** — Scrum Master

### 💻 Engenharia
* **Arthur Leite** — Backend
* **Pedro Pinzon** — Pix e webhooks
* **Júlia Camara** — Frontend
* **Victor Nadler** — Banco de dados

### 📈 Negócios
* **Lucas Fonteles** — Discovery
* **Augusto Venâncio** — Mercado e finanças

---

## 🚀 Requisitos e Como Executar

### Opção 1 — Via Docker Compose (mais rápida)

**Pré-requisito:** Docker com Docker Compose instalado.

1. Clone o repositório e entre na pasta do projeto:
```bash
git clone https://github.com/arthurlcpessoa/varzea.git
cd varzea/varzea
```

2. Suba a aplicação e o banco de dados:
```bash
docker compose up -d
```

3. Acesse no navegador:
```url
http://localhost:3333
```

* **Login de demonstração:** `matheus@varzea.com` / `varzea123` *(também é possível criar uma conta nova pela tela de cadastro)*.
* O banco PostgreSQL é inicializado automaticamente na primeira subida com `ddl.sql` e `seed_dml.sql`, mantendo todos os dados persistidos no volume `varzea_pgdata` entre reinícios (`docker compose down` / `docker compose up -d`).
* Para zerar o banco e recriar a carga inicial: `docker compose down -v`.

---

### Opção 2 — Execução Local (desenvolvimento)

**Pré-requisitos:** Node.js 20+ (`npm`) e PostgreSQL.

1. Crie dois bancos vazios no PostgreSQL: `varzea_app` (aplicação) e `varzea_test` (testes automatizados).
2. Copie o arquivo de variáveis de ambiente e informe a senha do seu PostgreSQL:
```bash
cd varzea/varzea
cp server/.env.example server/.env
```
3. Instale as dependências, gere o Prisma Client, crie as tabelas e carregue os dados iniciais:
```bash
npm run setup
```
4. Inicie a API e o painel em modo de desenvolvimento:
```bash
npm run dev
```

* **Painel web:** `http://localhost:5173`
* **API:** `http://localhost:3333/api`

#### Scripts úteis
| Comando | Descrição |
| --- | --- |
| `npm run dev` | Sobe API e painel web com recarga automática |
| `npm run build` | Compila API (`server/dist`) e painel (`web/dist`) |
| `npm test` | Recria `varzea_test` e executa a suíte Vitest + Supertest |
| `npm run typecheck` | Executa checagem de tipos TypeScript em `server` e `web` |
| `npm run db:reset -w server` | Recria as tabelas (`ddl.sql`) e a carga inicial (`seed_dml.sql`) |
