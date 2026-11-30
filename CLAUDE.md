# CLAUDE.md: Contexto do projeto Várzea

Este arquivo dá ao Claude Code o contexto do projeto. Leia antes de qualquer alteração.

## O projeto

**Várzea** é uma startup de alunos de Sistemas de Informação da CESAR School (Recife-PE).
Ela organiza o futebol amador ("pelada"): lista de presença, cobrança por Pix, sorteio de
times, jogo ao vivo e estatísticas. O app funciona junto com um bot de WhatsApp chamado
**VarzIA** (PELA-BOT).

O problema que resolvemos: o organizador da pelada faz tudo à mão. Monta a lista no
WhatsApp, cobra um por um, confere prints de Pix e sorteia os times. Quando alguém
falta ou não paga, o prejuízo sai do bolso dele.

## Equipe

Arthur Leite, Augusto Venâncio, Júlia Camara, Júlio Nogueira, Lucas Fonteles,
Pedro Pinzon e Roberto Figueiroa.

## Estrutura do repositório

```
CLAUDE.md                este arquivo
varzea/
  database/              BANCO DE DADOS (PostgreSQL)
    ddl.sql              cria as 12 tabelas e todas as regras
    seed_dml.sql         dados de demonstração
    demo_violacoes.sql   testes que mostram o banco barrando dados inválidos
  server/                API Node.js (Express 5 + Prisma + Zod)
    prisma/schema.prisma mapeia os modelos do código para as tabelas do banco
    src/                 rotas, serviços (presença, Pix, sorteio, bot), domínio
    test/                testes automatizados (Vitest + Supertest)
  web/                   painel React 19 + Vite
```

## Banco de dados: regra mais importante

**Um único banco serve o app e a Avaliação 2 de Banco de Dados.**

- A estrutura é definida **somente** por `varzea/database/ddl.sql`.
- O app acessa as tabelas pelo Prisma. Em `schema.prisma`, os modelos e campos têm nomes
  em inglês (como o código usa: `Match`, `priceCents`) e o `@map`/`@@map` traduz para os
  nomes reais em português (`partida`, `preco_centavos`).
- **Nunca rodar `prisma db push` nem `prisma migrate`**: eles tentariam recriar o banco do
  jeito do Prisma e apagariam os CHECKs e os nomes das constraints.
- Para mudar o banco, alterar **juntos**: `ddl.sql`, `seed_dml.sql` (se preciso),
  `schema.prisma` e, se mudar nome de constraint, o `demo_violacoes.sql` e os slides.
- Os valores dos CHECKs (status, papéis, posições, faixas) são **iguais** aos validados no
  código (`server/src/lib/domain.ts` e os schemas Zod das rotas). Se mudar um, mudar o outro.

## Como rodar

- PostgreSQL local (o grupo usa a versão 19 com pgAdmin 4 no Windows).
- Bancos: `varzea_app` (app), `varzea_test` (testes automáticos) e, para a prova no
  pgAdmin, qualquer banco (ex.: `Varzea`).
- `server/.env` (copiar de `.env.example`) com `DATABASE_URL` e `TEST_DATABASE_URL`.
- Na pasta `varzea/`:
  - `npm run setup`: instala, roda `prisma generate`, cria as tabelas e insere o seed
    (via `prisma db execute` com os arquivos de `database/`).
  - `npm run dev`: API em http://localhost:3333 e painel em http://localhost:5173.
  - `npm run db:reset -w server`: recria tudo do zero.
  - `npm test`: recria `varzea_test` vazio com o `ddl.sql` e roda os testes.
- Login de demonstração: `matheus@varzea.com` / `varzea123` (todos do seed usam essa senha).
- No pgAdmin: rodar `ddl.sql` e depois `seed_dml.sql`. O seed usa IDs fixos, então rodar o
  seed duas vezes sem o DDL antes dá erro de chave duplicada.

## Avaliação 2 de Banco de Dados (Modelo Físico)

- **Apresentação presencial:** 02/12, 15 minutos no máximo. Todos os integrantes falam.
- **Entrega:** até 07/12. Arquivos obrigatórios (não renomear): `ddl.sql`, `seed_dml.sql`
  (mínimo de 3 registros por tabela) e a apresentação em PDF.
- O professor avalia:
  - tipos adequados;
  - PK, FK nomeadas com ON DELETE justificado, UNIQUE, NOT NULL, DEFAULT e CHECK;
  - relacionamentos 1:1, 1:N, N:M e entidade fraca;
  - scripts rodando ao vivo e o banco barrando dados inválidos.
- Não existe modelo lógico do Módulo 1 disponível; o modelo físico partiu do app.

## Regra de estilo: manter SIMPLES

O grupo precisa estudar e explicar o SQL, então:
- **Não usar:** triggers, views, funções PL/pgSQL, expressões regulares ou índices parciais.
- CHECKs simples: `IN (...)`, `BETWEEN`, `> 0`, `LIKE '%@%'`, comparação entre colunas.
- Comentários curtos em português explicando o motivo de cada regra.
- Perguntar antes de adicionar complexidade.

## Modelo físico: 12 tabelas

| Tabela | Modelo Prisma | Destaques |
|---|---|---|
| `usuario` | User | e-mail UNIQUE + CHECK de @; senha em hash bcrypt |
| `recuperacao_senha` | PasswordReset | token_hash UNIQUE; CHECK expira_em > criado_em; FK CASCADE |
| `clube` | Club | chave Pix para gerar o Pix copia e cola |
| `membro_clube` | ClubMember | **associativa N:M** usuario x clube. id_usuario opcional (jogador sem conta). Papel DIRETORIA/COMISSAO/JOGADOR, posição GOLEIRO/DEFESA/MEIO/ATAQUE, nível de 1 a 5. UNIQUE (id_clube, id_usuario) e (id_clube, telefone). FK clube CASCADE, FK usuario **SET NULL**. Remoção lógica com `ativo` |
| `convite` | Invite | código UNIQUE; FK para clube e para membro (criado_por) CASCADE |
| `config_bot` | BotConfig | **entidade fraca 1:1**: PK = id_clube (FK CASCADE) |
| `mensagem_bot` | BotMessage | direção IN/OUT |
| `partida` | Match | FK clube **RESTRICT**; CHECK de duração (10 a 300), vagas (2 a 100), preço (0 a 100000 centavos), status SCHEDULED/LIVE/FINISHED/CANCELED |
| `inscricao` | MatchParticipant | **associativa N:M** membro x partida (a "lista"). UNIQUE (id_partida, id_membro). Presença CONFIRMED/PENDING/DECLINED/WAITLIST; pagamento PENDING/PAID/EXEMPT; equipe A/B. FKs **RESTRICT** |
| `pagamento` | Payment | 1:N com inscricao (FK **RESTRICT**). txid UNIQUE. Status PENDING/CONFIRMED/CANCELED. CHECK: CONFIRMED exige conferido_em. FK conferido_por SET NULL |
| `lance` | MatchEvent | gols com autor e assistência (FKs SET NULL); CHECK assistente diferente do autor |
| `aviso` | Announcement | recados do clube e do mural da partida |

Tipos:
- IDs em `VARCHAR(30)`: o app gera cuid; o seed usa IDs legíveis como `usr_matheus`.
- Dinheiro em centavos (`INTEGER`): o app inteiro trabalha assim.
- Datas em `TIMESTAMPTZ`, e no Prisma `@db.Timestamptz(3)`.

**Números atuais** (citados no slide 9; atualizar se mudarem):
12 PK, 18 FK (4 RESTRICT, 10 CASCADE, 4 SET NULL), 7 UNIQUE (2 compostas), 26 CHECK,
78 colunas NOT NULL.

## Decisões de projeto (defender na apresentação)

- **Papel é por clube, não por pessoa**: a mesma pessoa é diretoria num clube e jogador em
  outro. Por isso não há especialização organizador/jogador; o papel fica em `membro_clube`.
- **Jogador sem conta**: `membro_clube.id_usuario` é opcional.
- **config_bot** é entidade fraca (PK = FK id_clube), o que também garante o 1:1.
- **Remoção lógica** (`ativo = FALSE`) e cancelamento por status: nada com histórico é apagado.
- **Estatísticas derivadas** da tabela `lance`, sem colunas somadas.
- **Centavos INTEGER** em vez de NUMERIC: exato, padrão do Pix e do código.
- Pergunta provável sobre PK composta: as chaves naturais compostas são garantidas por
  UNIQUE (`uk_membro_clube_usuario`, `uk_inscricao_partida_membro`), e a PK é um ID
  substituto porque outras tabelas e o app referenciam esses registros.

## Demonstração ao vivo (`database/demo_violacoes.sql`)

São 12 testes. Os testes 1 a 10 devem dar ERRO; os testes 11 (CASCADE) e 12 (SET NULL)
dão certo e terminam com ROLLBACK. No pgAdmin, rodar um teste por vez (selecionar + F5).

Testes usados na apresentação:
- 1: UNIQUE da inscrição
- 3: CHECK de preço negativo
- 7: CHECK de pagamento confirmado sem data
- 10: RESTRICT ao apagar partida
- 12: SET NULL ao apagar a conta

## Divisão da apresentação (16 slides + apêndice)

| Integrante | Slides |
|---|---|
| Júlio Nogueira | 1 capa, 4 telas, 7 integração com o app, 16 fechamento |
| Lucas Fonteles | 2 problema, 14 jogo ao vivo e avisos |
| Augusto Venâncio | 3 impacto, 10 usuários e elenco |
| Roberto Figueiroa | 5 SGBD e tipos, 6 diagrama, 8 decisões |
| Pedro Pinzon | 9 números e ON DELETE, 11 clube, convite e bot |
| Júlia Camara | 12 partida e lista; narra a demo |
| Arthur Leite | 13 pagamento; executa a demo |

## Ao ajudar neste projeto

- Responder em português.
- Antes de editar o banco, ler `ddl.sql`, `seed_dml.sql` e `schema.prisma` inteiros.
- Depois de qualquer mudança no banco: rodar `npm run db:reset -w server`, `npm test` e
  `npm run typecheck`.
- Não renomear os arquivos de entrega.
- Explicar as mudanças de forma didática: o grupo vai ser questionado individualmente.
