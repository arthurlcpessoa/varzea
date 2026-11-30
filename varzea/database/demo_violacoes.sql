-- =====================================================================
-- VÁRZEA - Roteiro da execução ao vivo
-- Rode DEPOIS do ddl.sql e do seed_dml.sql.
--
-- Como usar no pgAdmin: selecione UM teste por vez com o mouse e aperte F5.
-- Os testes 1 a 10 devem dar ERRO: é o banco barrando a regra.
-- Os testes 11 e 12 dão certo e mostram o ON DELETE funcionando
-- (eles terminam com ROLLBACK, então não alteram os dados).
-- =====================================================================


-- TESTE 1 - UNIQUE: o Matheus não pode entrar duas vezes na lista da mesma partida
INSERT INTO inscricao (id_inscricao, id_partida, id_membro) VALUES ('teste_1', 'ptd_proxima', 'mbr_matheus');
-- Erro esperado: uk_inscricao_partida_membro


-- TESTE 2 - UNIQUE: não existem duas contas com o mesmo e-mail
INSERT INTO usuario (id_usuario, nome, email, senha_hash) VALUES ('teste_2', 'Outro Matheus', 'matheus@varzea.com', 'hash');
-- Erro esperado: uk_usuario_email


-- TESTE 3 - CHECK: o preço da partida não pode ser negativo (valores em centavos)
INSERT INTO partida (id_partida, id_clube, titulo, data_hora, local, preco_centavos)
VALUES ('teste_3', 'clb_resenha', 'Pelada de quarta', CURRENT_DATE + 9 + TIME '20:00', 'Arena Boa Viagem', -2500);
-- Erro esperado: ck_partida_preco


-- TESTE 4 - CHECK: status da partida só aceita os valores previstos
UPDATE partida SET status = 'ADIADA' WHERE id_partida = 'ptd_proxima';
-- Erro esperado: ck_partida_status


-- TESTE 5 - CHECK: o nível técnico do jogador vai de 1 a 5
UPDATE membro_clube SET nivel = 6 WHERE id_membro = 'mbr_bruno';
-- Erro esperado: ck_membro_clube_nivel


-- TESTE 6 - CHECK: ninguém dá assistência para si mesmo
INSERT INTO lance (id_lance, id_partida, equipe, id_autor, id_assistente, segundo)
VALUES ('teste_6', 'ptd_passada', 'A', 'mbr_matheus', 'mbr_matheus', 2700);
-- Erro esperado: ck_lance_assistencia


-- TESTE 7 - CHECK: pagamento confirmado precisa ter a data da conferência
UPDATE pagamento SET status = 'CONFIRMED' WHERE id_pagamento = 'pag_p2_rafael';
-- Erro esperado: ck_pagamento_conferido


-- TESTE 8 - FK: gol de um jogador que não existe no elenco
INSERT INTO lance (id_lance, id_partida, equipe, id_autor, segundo)
VALUES ('teste_8', 'ptd_passada', 'A', 'mbr_fantasma', 2700);
-- Erro esperado: fk_lance_autor


-- TESTE 9 - NOT NULL: cadastro sem e-mail
INSERT INTO usuario (id_usuario, nome, senha_hash) VALUES ('teste_9', 'Sem Email', 'hash');
-- Erro esperado: violates not-null constraint (coluna email)


-- TESTE 10 - ON DELETE RESTRICT: apagar uma partida que já tem lista e pagamentos
DELETE FROM partida WHERE id_partida = 'ptd_passada';
-- Erro esperado: fk_inscricao_partida (para cancelar, o app muda o status para CANCELED)


-- TESTE 11 - ON DELETE CASCADE: apagar um clube apaga a configuração do bot dele
-- (config_bot é entidade fraca: não existe sem o clube)
BEGIN;
INSERT INTO clube (id_clube, nome) VALUES ('clb_teste', 'Clube Teste');
INSERT INTO config_bot (id_clube) VALUES ('clb_teste');
DELETE FROM clube WHERE id_clube = 'clb_teste';
SELECT COUNT(*) AS config_bot_do_clube_teste FROM config_bot WHERE id_clube = 'clb_teste';  -- resultado: 0
ROLLBACK;


-- TESTE 12 - ON DELETE SET NULL: o Bruno apaga a conta (LGPD), mas continua
-- no elenco e no histórico de gols, só que sem login (id_usuario vira NULL)
BEGIN;
DELETE FROM usuario WHERE id_usuario = 'usr_bruno';
SELECT id_membro, nome, id_usuario FROM membro_clube WHERE id_membro = 'mbr_bruno';  -- id_usuario = NULL
ROLLBACK;
