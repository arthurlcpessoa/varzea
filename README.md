Várzea ⚽

Plataforma de gestão de futebol amador. Equipe 5 · CESAR School · Projetos 4 · 2026.2

A Várzea tira do organizador da pelada o trabalho manual: confirmar presença, cobrar e conferir Pix, montar os times e acompanhar a partida. É formada por um painel web (celular e computador) e pela VarzIA (PELA-BOT), o assistente de WhatsApp dos jogadores.

Estado atual: MVP funcional. O WhatsApp roda em modo simulado e a conferência do Pix é manual. Veja Limitações atuais.

Sumário
Funcionalidades
Tecnologias
Como rodar com Docker
Como rodar para desenvolver
Variáveis de ambiente
Banco de dados
Estrutura do projeto
Permissões
VarzIA
API
Decisões em aberto
Limitações atuais
Equipe
Funcionalidades
Área	O que faz	Requisitos
Conta	Cadastro, login, sair e recuperação de senha	RF01–RF04, RN01, RN02, RNF05
Clubes	Criar clube, convidar por link ou código, participar de vários	RF05–RF10, RN03, RN04
Elenco	Nome, apelido, telefone, posição, goleiro, nível técnico e função	RF11–RF14, RN06, RN07
Acesso	Permissões por função e isolamento entre clubes	RF15, RN05, RN19, RNF06
Remoção	Tira a pessoa do clube sem apagar a conta	RF13, RN20
Partidas	Criar, editar, cancelar, definir vagas e valor	RF16–RF20, RN09
Presença	Lista de espera com promoção automática	RF19, RF21, RN10
Pagamentos	Pix copia e cola por jogador, conferência e histórico	RF27–RF32, RN11, RN12
Times	Sorteio equilibrado (goleiros, posições, nível) e ajuste manual	RF33–RF36, RN13, RN14
Ao vivo	Cronômetro, pausa, tempos, gols e assistências	RF37–RF42, RN15, RN16
Tempo real	Quem acompanha a partida recebe atualizações (SSE)	RF45, RNF11
Estatísticas	Artilharia, assistências, jogos e resultados	RF43, RF44, RN18
Comunicação	Mural da partida e avisos do clube	RF46, RF47
VarzIA	Convite, confirmação, Pix, lista e lembrete de pagamento	RF22–RF28
Interface	Layout responsivo (celular, tablet e computador)	RNF03, RNF04

O visual do painel parte do protótipo feito no Figma Make. As regras seguem a Documentação de Requisitos v1.0.

Tecnologias
Camada	Tecnologias
Painel web	React 19, React Router, Vite, Tailwind CSS 4, TypeScript
API	Node.js, Express 5, Zod, JWT, bcrypt, Helmet, TypeScript
Banco	PostgreSQL, acessado pelo Prisma
Testes	Vitest e Supertest
Infraestrutura	Docker e Docker Compose

O repositório usa npm workspaces: server/ (API) e web/ (painel).

Todos os comandos deste README são executados dentro da pasta varzea/.

bash
git clone https://github.com/arthurlcpessoa/varzea.git
cd varzea/varzea
Como rodar com Docker

É o caminho mais curto para ver o app funcionando. Requisito: Docker com Docker Compose.

bash
docker compose up -d

Acesse http://localhost:3333. Nesse modo, a própria API entrega o painel.

O Compose sobe dois serviços:

Serviço	Imagem	Papel
db	jnog01/varzea-db:1.0	PostgreSQL 17 que, na primeira inicialização, executa ddl.sql e seed_dml.sql
app	jnog01/varzea-app:1.0	API e painel compilados; só inicia depois que o banco está saudável

Os usuários de demonstração estão descritos no cabeçalho de database/seed_dml.sql.

Comando	O que faz
docker compose logs -f app	Mostra os logs da API, incluindo as mensagens simuladas da VarzIA
docker compose down	Para os serviços e mantém os dados
docker compose down -v	Para os serviços e apaga os dados; a próxima subida recria o banco
Testando alterações no código

O docker-compose.yml usa imagens prontas e não compila o código local. Para ver suas alterações, gere as imagens na sua máquina antes de subir:

bash
docker build -f db.Dockerfile  -t jnog01/varzea-db:1.0 .
docker build -f app.Dockerfile -t jnog01/varzea-app:1.0 .
docker compose up -d

Se mudar o ddl.sql ou o seed_dml.sql, rode também docker compose down -v antes do up: os scripts só são executados em um banco vazio.

Bom saber
A porta do banco não é publicada, então o pgAdmin da sua máquina não o acessa.
As senhas e o JWT_SECRET do docker-compose.yml estão visíveis no repositório e servem apenas para demonstração local. Troque todos antes de publicar o sistema.
O container roda em modo de produção, por isso o link de recuperação de senha não aparece na tela.
As datas das partidas de demonstração são calculadas no dia em que o banco é criado. Para renová-las, use docker compose down -v.
Como rodar para desenvolver

Requisitos: Node.js 20.19+ ou 22.12+, npm e PostgreSQL (com pgAdmin, por exemplo).

1. Crie dois bancos vazios no PostgreSQL:

varzea_app: usado pelo app
varzea_test: usado pelos testes automáticos

2. Crie o arquivo de configuração e coloque a senha do seu usuário postgres nas duas URLs:

bash
cp server/.env.example server/.env

Caracteres especiais na senha precisam ser codificados (@ vira %40, # vira %23).

3. Instale as dependências, prepare o banco e inicie:

bash
npm run setup
npm run dev
Serviço	Endereço
Painel	http://localhost:5173
API	http://localhost:3333/api
Verificação de saúde	http://localhost:3333/api/health
Comandos
Comando	O que faz
npm run setup	Instala dependências, gera o cliente Prisma, cria as tabelas e insere os dados
npm run dev	Sobe API e painel com recarga automática
npm test	Recria as tabelas em varzea_test e roda os testes da API
npm run typecheck	Checa os tipos dos dois projetos
npm run build	Compila a API (server/dist) e o painel (web/dist)
npm run db:reset -w server	⚠️ Apaga tudo e recria as tabelas e os dados de demonstração
Produção sem Docker
bash
npm run build
NODE_ENV=production node server/dist/index.js

Defina DATABASE_URL, JWT_SECRET e APP_URL como variáveis de ambiente do servidor. A API passa a entregar também o painel compilado.

Variáveis de ambiente
Variável	Para que serve	Padrão no código
DATABASE_URL	Conexão com o banco do app	obrigatória
TEST_DATABASE_URL	Conexão com o banco de testes	postgres:postgres@localhost:5432/varzea_test
JWT_SECRET	Assina os tokens de login	obrigatória em produção
PORT	Porta da API (o proxy do Vite espera 3333)	3333
APP_URL	Endereço do painel, usado no link de recuperação de senha	http://localhost:5173
WHATSAPP_PROVIDER	Provedor de WhatsApp (só existe console)	console
PIX_PROVIDER	Provedor de Pix (só existe manual)	manual
BOT_WEBHOOK_SECRET	Se definida, o webhook exige o cabeçalho X-Webhook-Secret	sem proteção
Banco de dados

O banco é PostgreSQL, com 12 tabelas. Os scripts ficam em database/:

Arquivo	O que é
ddl.sql	Cria as tabelas e regras (PK, FK com ON DELETE, UNIQUE, NOT NULL, CHECK)
seed_dml.sql	Dados de demonstração
demo_violacoes.sql	12 testes que mostram o banco barrando dados inválidos e aplicando o ON DELETE

São os mesmos scripts da Avaliação 2 de Banco de Dados.

Tabela	Guarda
usuario	Contas de acesso
recuperacao_senha	Tokens de "esqueci minha senha"
clube	Clubes e chave Pix
membro_clube	Elenco, função, posição e nível
convite	Códigos de convite
config_bot	Configuração da VarzIA em cada clube
mensagem_bot	Mensagens recebidas e enviadas
partida	Partidas
inscricao	Presença, pagamento e time de cada jogador
pagamento	Cobranças Pix e conferências
lance	Gols e assistências
aviso	Avisos do clube e mural da partida
⚠️ Regras para alterar o banco
A estrutura é definida somente pelo ddl.sql.
Não use prisma db push nem prisma migrate.
Para mudar o banco, altere juntos o ddl.sql, o server/prisma/schema.prisma e, se necessário, o seed_dml.sql e o demo_violacoes.sql.
No schema.prisma, os modelos têm nomes em inglês e o @map / @@map traduz para os nomes em português.
Os valores dos CHECK precisam ser iguais aos de server/src/lib/domain.ts e aos validados nas rotas.

Depois de mudar o banco:

bash
npm run db:reset -w server
npm test
npm run typecheck
Estrutura do projeto
varzea/
├── database/               scripts SQL
├── server/                 API
│   ├── prisma/             mapeamento do Prisma
│   ├── src/
│   │   ├── routes/         autenticação, clubes, partidas e webhook do bot
│   │   ├── services/       presença, pagamentos, sorteio, bot, Pix, WhatsApp e tempo real
│   │   ├── middleware/     autenticação e permissões
│   │   └── lib/            domínio, segurança e utilitários HTTP
│   └── test/               testes automatizados
├── web/                    painel
│   └── src/
│       ├── pages/          telas
│       ├── components/     estrutura e componentes de interface
│       └── lib/            cliente da API, sessão e formatação
├── app.Dockerfile          imagem da API com o painel
├── db.Dockerfile           imagem do banco
└── docker-compose.yml      sobe os dois serviços
Permissões

A função é definida por clube: a mesma pessoa pode ser da diretoria em um e jogadora em outro.

Ação	Diretoria	Comissão	Jogador
Alterar dados do clube	✅	—	—
Adicionar jogadores e criar convites	✅	✅	—
Editar outros jogadores	✅	✅	—
Atribuir funções e remover pessoas	✅	—	—
Gerenciar partidas, times e jogo ao vivo	✅	✅	—
Gerenciar pagamentos	✅	✅	—
Configurar a VarzIA	✅	✅	—
Publicar avisos do clube	✅	✅	—
Responder a própria presença e escrever no mural	✅	✅	✅

Na lista do elenco, telefones aparecem para a diretoria, a comissão e o próprio dono do número. O nível técnico é exibido apenas para a diretoria e a comissão. A matriz fica em server/src/lib/domain.ts.

VarzIA

O jogador é identificado pelo telefone cadastrado no elenco. Mensagens aceitas:

Mensagem	Resposta
VOU	Confirma presença ou entra na lista de espera
NÃO VOU	Registra a ausência e libera a vaga
PIX	Envia o Pix copia e cola (exige presença confirmada)
LISTA	Mostra quem confirmou
PARTIDA	Mostra data, horário, local e vagas

Qualquer outra mensagem recebe a lista de comandos.

Para testar sem WhatsApp, use o simulador na tela da VarzIA, no painel. Integrações externas chamam o webhook:

POST /api/bot/webhook/:clubId
{ "from": "5581999990001", "text": "vou" }
API

Todas as rotas começam com /api. Exigem Authorization: Bearer <token>, com estas exceções: cadastro, login, recuperação de senha, health, o webhook do bot e o stream (que recebe o token em ?token=).

Conta

POST /auth/register · POST /auth/login · POST /auth/forgot · POST /auth/reset
GET|PATCH /auth/me

Clubes

GET|POST /clubs · POST /clubs/join · GET|PATCH /clubs/:id
GET|POST /clubs/:id/members · PATCH|DELETE /clubs/:id/members/:memberId
POST /clubs/:id/invites · GET|POST /clubs/:id/matches · GET|POST /clubs/:id/announcements
GET /clubs/:id/stats · GET /clubs/:id/finance · GET /clubs/:id/activity
GET|PUT /clubs/:id/bot · GET /clubs/:id/bot/messages · POST /clubs/:id/bot/simulate

Partidas

GET|PATCH /matches/:id · POST /matches/:id/cancel
POST /matches/:id/attendance · PUT /matches/:id/attendance/:memberId
POST /matches/:id/teams/draw · PUT /matches/:id/teams/:memberId
POST /matches/:id/payment/charge · POST /matches/:id/payments/sync
POST /matches/:id/payments/:participantId/{confirm|revert|exempt}
POST /matches/:id/live/{start|pause|period|finish}
POST /matches/:id/events · DELETE /matches/:id/events/:eventId · GET /matches/:id/stream
GET|POST /matches/:id/wall · POST /matches/:id/broadcast
Decisões em aberto

A seção 7 da documentação de requisitos lista pontos pendentes. Estas são as escolhas iniciais, a validar com a equipe:

#	Ponto	Decisão inicial	Onde mudar
1	Campos obrigatórios	Nome, e-mail e senha (8+); telefone e apelido opcionais	routes/auth.ts
2	Mais de um clube	Permitido	routes/clubs.ts
3	Permissões	Conforme a matriz	lib/domain.ts
4	Identificação do Pix	txid por cobrança e conferência manual	services/pix/provider.ts
5	WhatsApp	Lógica independente do provedor, hoje simulada	services/whatsapp/provider.ts
6	Desistências	Promove o primeiro da espera; pagamento feito fica no histórico	services/attendance.ts
7	Sorteio	Goleiros primeiro, depois equilíbrio por posição e nível (1–5)	services/teamDraw.ts
8	Cronômetro e gols	Incluídos no MVP	routes/matches.ts
9	Indicadores	Gols, assistências, jogos e placares	routes/clubs.ts
10	Chat	Mural no painel; a conversa principal segue no WhatsApp	routes/matches.ts

Os caminhos da última coluna são relativos a server/src/.

Limitações atuais
WhatsApp: as mensagens são registradas no banco e no log, sem envio real. Falta implementar um WhatsAppProvider.
Disparos automáticos: os horários de convite e cobrança são salvos, mas ainda não há agendador. O envio é feito manualmente pelo painel.
Pix: não há consulta automática de pagamento. Falta um provedor com checkCharge.
E-mail: a recuperação de senha não envia e-mail. O link aparece na tela somente em desenvolvimento.
Tempo real: funciona em memória, para uma única instância da API.
Fora do MVP: encontrar peladas, buscar árbitros, goleiros e campos, e funções sociais.
Equipe

Arthur Leite · Augusto Venâncio · Júlia Camara · Júlio Nogueira · Lucas Fonteles · Pedro Pinzon · Roberto Figueiroa
