# Várzea

Plataforma de gestão de futebol amador desenvolvida pela Equipe 5 (Sistemas de Informação — CESAR School).

O sistema centraliza lista de presença, cobrança via Pix copia e cola, sorteio equilibrado de times, acompanhamento de jogo ao vivo, estatísticas e integração com o bot de WhatsApp VarzIA.

## Como rodar com Docker

Na pasta `varzea/`, com o Docker em execução:

```bash
docker compose up -d
```

A aplicação (API + painel web) fica disponível em `http://localhost:3333`. Os dados do PostgreSQL são mantidos no volume `varzea_pgdata`.

Login de demonstração: `matheus@varzea.com` / `varzea123`.

## Como rodar localmente (desenvolvimento)

Requisitos: Node.js 20+ e PostgreSQL.

1. Crie dois bancos vazios no PostgreSQL: `varzea_app` e `varzea_test`.
2. Copie `server/.env.example` para `server/.env` e ajuste as credenciais do PostgreSQL.
3. Na pasta `varzea/`, execute:

```bash
npm run setup
npm run dev
```

- API: `http://localhost:3333`
- Painel web: `http://localhost:5173`

### Scripts disponíveis

| Comando | Descrição |
| --- | --- |
| `npm run dev` | Sobe API e painel web em modo desenvolvimento |
| `npm run build` | Compila API (`server/dist`) e painel (`web/dist`) |
| `npm test` | Executa testes automatizados no banco `varzea_test` |
| `npm run typecheck` | Checagem de tipos TypeScript |
| `npm run db:reset -w server` | Recria tabelas e carga inicial via scripts SQL |

## Banco de dados

SGBD: **PostgreSQL**. A estrutura física é controlada pelos scripts em `database/`:

- `database/ddl.sql` — criação das 12 tabelas e constraints (`PK`, `FK` com `ON DELETE`, `UNIQUE`, `NOT NULL`, `CHECK`)
- `database/seed_dml.sql` — carga inicial de dados

O backend acessa essas tabelas pelo Prisma (`server/prisma/schema.prisma`), que mapeia os modelos para os nomes em português do banco. Não utilize `prisma db push` ou `prisma migrate` para não sobrescrever as constraints definidas no `ddl.sql`.

## Estrutura

```
database/          scripts SQL (ddl.sql, seed_dml.sql)
server/            API Node.js (Express 5 + Prisma + Zod)
web/               Painel web (React 19 + Vite)
db.Dockerfile      imagem Docker do PostgreSQL com carga inicial
app.Dockerfile     imagem Docker multi-stage da aplicação
docker-compose.yml orquestração de aplicação + banco com volume persistente
```
