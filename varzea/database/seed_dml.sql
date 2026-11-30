-- =====================================================================
-- VÁRZEA - Avaliação 2 - Modelo Físico
-- Script DML: carga inicial de dados (mínimo de 3 registros por tabela)
-- SGBD: PostgreSQL
--
-- Rode o ddl.sql antes.
-- Os IDs são textos legíveis (ex.: 'usr_matheus') para facilitar o estudo.
-- O app aceita qualquer texto como ID; os que ele mesmo cria são cuid.
--
-- Login de demonstração no app: matheus@varzea.com / varzea123
-- (todos os usuários deste seed usam a senha varzea123)
--
-- As datas das partidas usam CURRENT_DATE (hoje), assim a "próxima partida"
-- é sempre futura quando o app é aberto. Ex.: CURRENT_DATE + 2 = daqui a 2 dias.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. USUÁRIOS
-- ---------------------------------------------------------------------

INSERT INTO usuario (id_usuario, nome, apelido, telefone, email, senha_hash) VALUES
('usr_matheus',  'Matheus Carvalho', 'Matheus',  '5581999990001', 'matheus@varzea.com',  '$2b$10$bM9I9Ou5slSR.lGkr0vwc.P9ik/32DNzwAEcJWN1DpHF4lp4nyS6C'),
('usr_joao',     'João Lucas',       'João',     '5581999990002', 'joao@varzea.com',     '$2b$10$bM9I9Ou5slSR.lGkr0vwc.P9ik/32DNzwAEcJWN1DpHF4lp4nyS6C'),
('usr_bruno',    'Bruno Silva',      'Bruno',    '5581999990003', 'bruno@varzea.com',    '$2b$10$bM9I9Ou5slSR.lGkr0vwc.P9ik/32DNzwAEcJWN1DpHF4lp4nyS6C'),
('usr_fernanda', 'Fernanda Costa',   'Nanda',    '5581999990004', 'fernanda@varzea.com', '$2b$10$bM9I9Ou5slSR.lGkr0vwc.P9ik/32DNzwAEcJWN1DpHF4lp4nyS6C'),
('usr_paulo',    'Paulo Tavares',    'Paulinho', '5581999990005', 'paulo@varzea.com',    '$2b$10$bM9I9Ou5slSR.lGkr0vwc.P9ik/32DNzwAEcJWN1DpHF4lp4nyS6C');

INSERT INTO recuperacao_senha (id_recuperacao, id_usuario, token_hash, expira_em, usado_em, criado_em) VALUES
('rec_1', 'usr_matheus', '2fdaa90768b7f1efce8324d398d7fc0a6c0fa0fa3a31931f98573495aded20c5', '2026-11-10 09:00', '2026-11-10 08:10', '2026-11-10 08:00'), -- já usado
('rec_2', 'usr_bruno',   '9918dac1b7b137392aa2da1e22533f9465836bed52c424b612f9ad5fe6aa0dd9', '2026-11-20 23:00', NULL,               '2026-11-20 22:00'), -- expirou sem uso
('rec_3', 'usr_joao',    '1c82fcc886cd0942cbc7e762841e8be1ff325fadfa67d22647b713520f85a9ba', '2026-11-28 11:00', NULL,               '2026-11-28 10:00');


-- ---------------------------------------------------------------------
-- 2. CLUBE
-- ---------------------------------------------------------------------

INSERT INTO clube (id_clube, nome, cidade, uf, chave_pix, nome_recebedor_pix) VALUES
('clb_resenha',    'Resenha FC',          'Recife', 'PE', 'resenhafc@varzea.com', 'Resenha FC'),
('clb_espinheiro', 'Racha do Espinheiro', 'Recife', 'PE', 'fernanda@varzea.com',  'Fernanda Costa'),
('clb_aflitos',    'Fut dos Aflitos',     'Recife', 'PE', NULL,                   NULL);

-- Elenco. Quem tem id_usuario usa o app; quem não tem foi cadastrado pelo organizador.
-- João está em dois clubes: COMISSAO no Resenha FC e JOGADOR no Espinheiro (N:M).
INSERT INTO membro_clube (id_membro, id_clube, id_usuario, nome, apelido, telefone, papel, posicao, goleiro, nivel, ativo) VALUES
-- Resenha FC
('mbr_matheus', 'clb_resenha', 'usr_matheus', 'Matheus Carvalho', 'Matheus',   '5581999990001', 'DIRETORIA', 'ATAQUE',  FALSE, 4, TRUE),
('mbr_joao',    'clb_resenha', 'usr_joao',    'João Lucas',       'João',      '5581999990002', 'COMISSAO',  'MEIO',    FALSE, 4, TRUE),
('mbr_bruno',   'clb_resenha', 'usr_bruno',   'Bruno Silva',      'Bruno',     '5581999990003', 'JOGADOR',   'ATAQUE',  FALSE, 3, TRUE),
('mbr_gustavo', 'clb_resenha', NULL,          'Gustavo Dias',     'Gustavo',   '5581999990100', 'JOGADOR',   'GOLEIRO', TRUE,  4, TRUE),
('mbr_rafael',  'clb_resenha', NULL,          'Rafael Lima',      'Rafa',      '5581999990101', 'JOGADOR',   'DEFESA',  FALSE, 3, TRUE),
('mbr_andre',   'clb_resenha', NULL,          'André Souza',      'Dedé',      '5581999990102', 'JOGADOR',   'DEFESA',  FALSE, 2, TRUE),
('mbr_carlos',  'clb_resenha', NULL,          'Carlos Melo',      'Carlinhos', '5581999990103', 'JOGADOR',   'MEIO',    FALSE, 3, TRUE),
('mbr_pedro',   'clb_resenha', NULL,          'Pedro Alves',      'Pedrinho',  '5581999990104', 'JOGADOR',   'GOLEIRO', TRUE,  3, TRUE),
('mbr_diego',   'clb_resenha', NULL,          'Diego Costa',      'Diego',     '5581999990105', 'JOGADOR',   'MEIO',    FALSE, 5, TRUE),
('mbr_caio',    'clb_resenha', NULL,          'Caio Nunes',       'Caio',      '5581999990106', 'JOGADOR',   'MEIO',    FALSE, 2, FALSE), -- saiu do clube (remoção lógica)
-- Racha do Espinheiro
('mbr_fernanda',  'clb_espinheiro', 'usr_fernanda', 'Fernanda Costa', 'Nanda', '5581999990004', 'DIRETORIA', 'MEIO',   FALSE, 4, TRUE),
('mbr_esp_joao',  'clb_espinheiro', 'usr_joao',     'João Lucas',     'João',  '5581999990002', 'JOGADOR',   'MEIO',   FALSE, 4, TRUE),
('mbr_esp_lucas', 'clb_espinheiro', NULL,           'Lucas Ferreira', 'Lucão', '5581999990200', 'JOGADOR',   'DEFESA', FALSE, 4, TRUE),
-- Fut dos Aflitos
('mbr_paulo',      'clb_aflitos', 'usr_paulo', 'Paulo Tavares', 'Paulinho', '5581999990005', 'DIRETORIA', NULL,     FALSE, 3, TRUE),
('mbr_afl_thiago', 'clb_aflitos', NULL,        'Thiago Rocha',  'Thiagão',  '5581999990300', 'JOGADOR',   'ATAQUE', FALSE, 4, TRUE),
('mbr_afl_felipe', 'clb_aflitos', NULL,        'Felipe Santos', 'Felipe',   '5581999990301', 'JOGADOR',   'DEFESA', FALSE, 3, TRUE);

INSERT INTO convite (id_convite, id_clube, codigo, papel, expira_em, id_criado_por) VALUES
('cnv_1', 'clb_resenha',    'RES123', 'JOGADOR',  CURRENT_TIMESTAMP + INTERVAL '7 days', 'mbr_matheus'),
('cnv_2', 'clb_resenha',    'COM456', 'COMISSAO', CURRENT_TIMESTAMP + INTERVAL '7 days', 'mbr_matheus'),
('cnv_3', 'clb_espinheiro', 'ESP789', 'JOGADOR',  CURRENT_TIMESTAMP + INTERVAL '7 days', 'mbr_fernanda');

-- Configuração do bot: uma por clube (entidade fraca, PK = id_clube)
INSERT INTO config_bot (id_clube, ativo, grupo_whatsapp, horas_convite, horas_lembrete, promover_espera) VALUES
('clb_resenha',    TRUE,  '120363041234567890@g.us', 48, 6, TRUE),
('clb_espinheiro', TRUE,  NULL,                      24, 4, TRUE),
('clb_aflitos',    FALSE, NULL,                      48, 6, FALSE);

INSERT INTO mensagem_bot (id_mensagem, id_clube, direcao, telefone, texto, data_envio) VALUES
('msg_1', 'clb_resenha', 'IN',  '5581999990003', 'VOU',                                                      CURRENT_TIMESTAMP - INTERVAL '5 hours'),
('msg_2', 'clb_resenha', 'OUT', '5581999990003', 'Fechou, Bruno! Presença confirmada. Envie PIX para pagar.', CURRENT_TIMESTAMP - INTERVAL '5 hours'),
('msg_3', 'clb_resenha', 'IN',  '5581999990003', 'PIX',                                                      CURRENT_TIMESTAMP - INTERVAL '4 hours'),
('msg_4', 'clb_resenha', 'OUT', '5581999990003', 'Pague R$ 25,00 com o Pix copia e cola abaixo.',            CURRENT_TIMESTAMP - INTERVAL '4 hours');


-- ---------------------------------------------------------------------
-- 3. PARTIDA, LISTA E PAGAMENTO
-- ---------------------------------------------------------------------

INSERT INTO partida (id_partida, id_clube, titulo, data_hora, duracao_min, local, max_jogadores,
                     preco_centavos, observacoes, status, tempo_decorrido_seg, periodo) VALUES
-- jogo da semana passada, já finalizado
('ptd_passada',    'clb_resenha',    'Pelada de quarta', CURRENT_DATE - 7 + TIME '20:00', 90, 'Arena Boa Viagem',     14, 2500, NULL,                          'FINISHED', 5400, 2),
-- próxima pelada do Resenha FC
('ptd_proxima',    'clb_resenha',    'Pelada de quarta', CURRENT_DATE + 2 + TIME '20:00', 90, 'Arena Boa Viagem',     14, 2500, 'Levar colete verde e preto.', 'SCHEDULED', 0,    1),
('ptd_espinheiro', 'clb_espinheiro', 'Racha de quinta',  CURRENT_DATE + 3 + TIME '19:00', 60, 'Society Espinheiro',   10, 2000, NULL,                          'SCHEDULED', 0,    1),
-- cancelada por causa da chuva
('ptd_aflitos',    'clb_aflitos',    'Fut de segunda',   CURRENT_DATE - 2 + TIME '21:00', 90, 'Complexo dos Aflitos', 22, 1800, 'Cancelada: campo alagado.',   'CANCELED',  0,    1);

-- A lista de cada partida (presença, pagamento e time)
INSERT INTO inscricao (id_inscricao, id_partida, id_membro, status_presenca, status_pagamento, equipe, confirmado_em) VALUES
-- partida passada: Time A = Matheus, João, Gustavo, Rafael | Time B = Bruno, André, Carlos, Pedro
('ins_p1_matheus', 'ptd_passada', 'mbr_matheus', 'CONFIRMED', 'PAID', 'A', CURRENT_DATE - 9 + TIME '10:00'),
('ins_p1_joao',    'ptd_passada', 'mbr_joao',    'CONFIRMED', 'PAID', 'A', CURRENT_DATE - 9 + TIME '10:30'),
('ins_p1_gustavo', 'ptd_passada', 'mbr_gustavo', 'CONFIRMED', 'PAID', 'A', CURRENT_DATE - 9 + TIME '11:00'),
('ins_p1_rafael',  'ptd_passada', 'mbr_rafael',  'CONFIRMED', 'PAID', 'A', CURRENT_DATE - 9 + TIME '12:00'),
('ins_p1_bruno',   'ptd_passada', 'mbr_bruno',   'CONFIRMED', 'PAID', 'B', CURRENT_DATE - 9 + TIME '13:00'),
('ins_p1_andre',   'ptd_passada', 'mbr_andre',   'CONFIRMED', 'PAID', 'B', CURRENT_DATE - 9 + TIME '14:00'),
('ins_p1_carlos',  'ptd_passada', 'mbr_carlos',  'CONFIRMED', 'PAID', 'B', CURRENT_DATE - 9 + TIME '15:00'),
('ins_p1_pedro',   'ptd_passada', 'mbr_pedro',   'CONFIRMED', 'PAID', 'B', CURRENT_DATE - 9 + TIME '16:00'),
-- próxima partida: times ainda não sorteados
('ins_p2_matheus', 'ptd_proxima', 'mbr_matheus', 'CONFIRMED', 'PAID',    NULL, CURRENT_DATE - 1 + TIME '09:00'),
('ins_p2_joao',    'ptd_proxima', 'mbr_joao',    'CONFIRMED', 'PAID',    NULL, CURRENT_DATE - 1 + TIME '10:00'),
('ins_p2_gustavo', 'ptd_proxima', 'mbr_gustavo', 'CONFIRMED', 'PAID',    NULL, CURRENT_DATE - 1 + TIME '11:00'),
('ins_p2_bruno',   'ptd_proxima', 'mbr_bruno',   'CONFIRMED', 'PENDING', NULL, CURRENT_DATE - 1 + TIME '12:00'),
('ins_p2_rafael',  'ptd_proxima', 'mbr_rafael',  'CONFIRMED', 'PENDING', NULL, CURRENT_DATE - 1 + TIME '13:00'),
('ins_p2_andre',   'ptd_proxima', 'mbr_andre',   'DECLINED',  'PENDING', NULL, NULL),
-- partida do Espinheiro
('ins_p3_fernanda', 'ptd_espinheiro', 'mbr_fernanda',  'CONFIRMED', 'PAID',    NULL, CURRENT_DATE - 1 + TIME '08:00'),
('ins_p3_joao',     'ptd_espinheiro', 'mbr_esp_joao',  'CONFIRMED', 'PENDING', NULL, CURRENT_DATE - 1 + TIME '09:00'),
('ins_p3_lucas',    'ptd_espinheiro', 'mbr_esp_lucas', 'PENDING',   'PENDING', NULL, NULL);

-- Pagamentos (valores em centavos: 2500 = R$ 25,00)
INSERT INTO pagamento (id_pagamento, id_inscricao, valor_centavos, txid, pix_copia_cola, status, provedor,
                       id_conferido_por, conferido_em, data_criacao) VALUES
-- partida passada: todos pagos e conferidos
('pag_p1_matheus', 'ins_p1_matheus', 2500, 'VZ0A1B2C3D4E5F600001', NULL, 'CONFIRMED', 'manual', 'mbr_joao',    CURRENT_DATE - 9 + TIME '10:10', CURRENT_DATE - 9 + TIME '10:05'),
('pag_p1_joao',    'ins_p1_joao',    2500, 'VZ0A1B2C3D4E5F600002', NULL, 'CONFIRMED', 'manual', 'mbr_matheus', CURRENT_DATE - 9 + TIME '10:40', CURRENT_DATE - 9 + TIME '10:35'),
('pag_p1_gustavo', 'ins_p1_gustavo', 2500, 'VZ0A1B2C3D4E5F600003', NULL, 'CONFIRMED', 'manual', 'mbr_matheus', CURRENT_DATE - 9 + TIME '11:10', CURRENT_DATE - 9 + TIME '11:05'),
('pag_p1_rafael',  'ins_p1_rafael',  2500, 'VZ0A1B2C3D4E5F600004', NULL, 'CONFIRMED', 'manual', 'mbr_matheus', CURRENT_DATE - 9 + TIME '12:10', CURRENT_DATE - 9 + TIME '12:05'),
('pag_p1_bruno',   'ins_p1_bruno',   2500, 'VZ0A1B2C3D4E5F600005', NULL, 'CONFIRMED', 'manual', 'mbr_joao',    CURRENT_DATE - 9 + TIME '13:10', CURRENT_DATE - 9 + TIME '13:05'),
('pag_p1_andre',   'ins_p1_andre',   2500, 'VZ0A1B2C3D4E5F600006', NULL, 'CONFIRMED', 'manual', 'mbr_joao',    CURRENT_DATE - 9 + TIME '14:10', CURRENT_DATE - 9 + TIME '14:05'),
('pag_p1_carlos',  'ins_p1_carlos',  2500, 'VZ0A1B2C3D4E5F600007', NULL, 'CONFIRMED', 'manual', 'mbr_matheus', CURRENT_DATE - 9 + TIME '15:10', CURRENT_DATE - 9 + TIME '15:05'),
('pag_p1_pedro',   'ins_p1_pedro',   2500, 'MANUAL17945000000001', NULL, 'CONFIRMED', 'manual', 'mbr_matheus', CURRENT_DATE - 7 + TIME '19:50', CURRENT_DATE - 7 + TIME '19:50'), -- pagou em dinheiro na quadra
-- próxima partida
('pag_p2_matheus', 'ins_p2_matheus', 2500, 'VZ0A1B2C3D4E5F600011', NULL, 'CONFIRMED', 'manual', 'mbr_joao',    CURRENT_DATE - 1 + TIME '09:10', CURRENT_DATE - 1 + TIME '09:05'),
('pag_p2_joao',    'ins_p2_joao',    2500, 'VZ0A1B2C3D4E5F600012', NULL, 'CONFIRMED', 'manual', 'mbr_matheus', CURRENT_DATE - 1 + TIME '10:10', CURRENT_DATE - 1 + TIME '10:05'),
('pag_p2_gustavo', 'ins_p2_gustavo', 2500, 'VZ0A1B2C3D4E5F600013', NULL, 'CONFIRMED', 'manual', 'mbr_matheus', CURRENT_DATE - 1 + TIME '11:10', CURRENT_DATE - 1 + TIME '11:05'),
('pag_p2_bruno_1', 'ins_p2_bruno',   2500, 'VZ0A1B2C3D4E5F600014', NULL, 'CANCELED',  'manual', NULL,          NULL,                            CURRENT_DATE - 1 + TIME '12:05'), -- Pix antigo cancelado
('pag_p2_bruno_2', 'ins_p2_bruno',   2500, 'VZ0A1B2C3D4E5F600015', '00020126360014BR.GOV.BCB.PIX0114resenhafc@varzea.com52040000530398654052500', 'PENDING', 'manual', NULL, NULL, CURRENT_TIMESTAMP - INTERVAL '4 hours'),
('pag_p2_rafael',  'ins_p2_rafael',  2500, 'VZ0A1B2C3D4E5F600016', '00020126360014BR.GOV.BCB.PIX0114resenhafc@varzea.com52040000530398654052500', 'PENDING', 'manual', NULL, NULL, CURRENT_TIMESTAMP - INTERVAL '3 hours'),
-- partida do Espinheiro
('pag_p3_fernanda', 'ins_p3_fernanda', 2000, 'VZ0A1B2C3D4E5F600021', NULL, 'CONFIRMED', 'manual', 'mbr_fernanda', CURRENT_DATE - 1 + TIME '08:10', CURRENT_DATE - 1 + TIME '08:05'),
('pag_p3_joao',     'ins_p3_joao',     2000, 'VZ0A1B2C3D4E5F600022', '00020126360014BR.GOV.BCB.PIX0119fernanda@varzea.com52040000530398654052000', 'PENDING', 'manual', NULL, NULL, CURRENT_TIMESTAMP - INTERVAL '2 hours');


-- ---------------------------------------------------------------------
-- 4. JOGO AO VIVO E COMUNICAÇÃO
-- ---------------------------------------------------------------------

-- Gols da partida passada: Time A 3 x 2 Time B
INSERT INTO lance (id_lance, id_partida, tipo, equipe, id_autor, id_assistente, segundo) VALUES
('lnc_1', 'ptd_passada', 'GOAL', 'A', 'mbr_matheus', 'mbr_joao',   180),   -- 3'  Matheus, assistência do João
('lnc_2', 'ptd_passada', 'GOAL', 'B', 'mbr_bruno',   NULL,         420),   -- 7'  Bruno
('lnc_3', 'ptd_passada', 'GOAL', 'A', 'mbr_gustavo', NULL,         720),   -- 12' Gustavo, o goleiro!
('lnc_4', 'ptd_passada', 'GOAL', 'A', 'mbr_matheus', 'mbr_rafael', 1900),  -- 31' Matheus, assistência do Rafael
('lnc_5', 'ptd_passada', 'GOAL', 'B', 'mbr_carlos',  'mbr_bruno',  2600);  -- 43' Carlos, assistência do Bruno

INSERT INTO aviso (id_aviso, id_clube, id_partida, id_autor, texto) VALUES
('avs_1', 'clb_resenha',    NULL,          'usr_matheus',  'Mensalidade do campo reajustada a partir do mês que vem. Valor da pelada segue R$ 25.'),
('avs_2', 'clb_resenha',    'ptd_proxima', 'usr_joao',     'Quem puder, chega 15 min antes para ajudar a montar as traves.'),
('avs_3', 'clb_espinheiro', NULL,          'usr_fernanda', 'Bem-vindos ao Racha do Espinheiro! Confirmem presença pelo bot.');


-- ---------------------------------------------------------------------
-- CONFERÊNCIA: quantos registros cada tabela tem
-- ---------------------------------------------------------------------
SELECT 'usuario' AS tabela, COUNT(*) AS registros FROM usuario
UNION ALL SELECT 'recuperacao_senha', COUNT(*) FROM recuperacao_senha
UNION ALL SELECT 'clube',             COUNT(*) FROM clube
UNION ALL SELECT 'membro_clube',      COUNT(*) FROM membro_clube
UNION ALL SELECT 'convite',           COUNT(*) FROM convite
UNION ALL SELECT 'config_bot',        COUNT(*) FROM config_bot
UNION ALL SELECT 'mensagem_bot',      COUNT(*) FROM mensagem_bot
UNION ALL SELECT 'partida',           COUNT(*) FROM partida
UNION ALL SELECT 'inscricao',         COUNT(*) FROM inscricao
UNION ALL SELECT 'pagamento',         COUNT(*) FROM pagamento
UNION ALL SELECT 'lance',             COUNT(*) FROM lance
UNION ALL SELECT 'aviso',             COUNT(*) FROM aviso;


-- ---------------------------------------------------------------------
-- RESUMO DO ELENCO DO RESENHA FC: posição, gols e assistências
-- (é este resultado que aparece no pgAdmin ao rodar o arquivo inteiro)
-- ---------------------------------------------------------------------
SELECT m.nome,
       m.papel,
       m.posicao,
       (SELECT COUNT(*) FROM lance l WHERE l.id_autor = m.id_membro)      AS gols,
       (SELECT COUNT(*) FROM lance l WHERE l.id_assistente = m.id_membro) AS assistencias
  FROM membro_clube m
 WHERE m.id_clube = 'clb_resenha' AND m.ativo = TRUE
 ORDER BY gols DESC, assistencias DESC, m.nome;
