-- ==========================================================
-- 1. ESTRUTURA (DDL)
-- ==========================================================

DROP TABLE IF EXISTS extracoes CASCADE;
DROP TABLE IF EXISTS ferramentas CASCADE;
DROP TABLE IF EXISTS anoes CASCADE;
DROP TABLE IF EXISTS clas CASCADE;
DROP TABLE IF EXISTS obituario_log CASCADE;

-- Tabela de Clãs
CREATE TABLE clas (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(50),
    estoque_cerveja_litros NUMERIC(10,2) DEFAULT 0
);

-- Tabela de Anões
CREATE TABLE anoes (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(50),
    cla_id INT REFERENCES clas(id),
    nivel_habilidade INT DEFAULT 1,
    status VARCHAR(20) DEFAULT 'Ativo' -- Ativo, Ferido, Morto
);

-- Tabela de Ferramentas
CREATE TABLE ferramentas (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(50),
    durabilidade INT CHECK (durabilidade >= 0 AND durabilidade <= 100),
    anao_id INT REFERENCES anoes(id)
);

-- Tabela de Extrações (Log de mineração)
CREATE TABLE extracoes (
    id SERIAL PRIMARY KEY,
    anao_id INT REFERENCES anoes(id),
    minerio VARCHAR(50),
    quantidade_kg NUMERIC(10,2),
    profundidade_metros INT,
    data_extracao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabela de Log para Trigger (Obituário)
CREATE TABLE obituario_log (
    id SERIAL PRIMARY KEY,
    nome_anao VARCHAR(50),
    data_morte TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    motivo VARCHAR(100)
);


-- ==========================================================
-- 2. POVOAMENTO (DML)
-- ==========================================================

INSERT INTO clas (nome, estoque_cerveja_litros) VALUES 
('Barbas de Ferro', 500.0),
('Martelos da Alvorada', 120.5),
('Filhos da Montanha', 300.0);

INSERT INTO anoes (nome, cla_id, nivel_habilidade) VALUES
('Urist McMiner', 1, 5),
('Gimli Son of Gloin', 2, 10),
('Durin o Jovem', 1, 3),
('Bombur o Faminto', 3, 2);

INSERT INTO ferramentas (nome, durabilidade, anao_id) VALUES
('Picareta de Aço', 100, 1),
('Machado de Batalha (Uso Misto)', 80, 2),
('Pá Enferrujada', 20, 3),
('Broca a Vapor', 95, 4);

INSERT INTO extracoes (anao_id, minerio, quantidade_kg, profundidade_metros) VALUES
(1, 'Ouro', 5.5, 100),
(2, 'Mithril', 1.2, 500),
(1, 'Carvão', 50.0, 50),
(3, 'Pedra', 100.0, 10);


-- ==========================================================
-- 3. VIEWS 
-- ==========================================================

-- 1. Relatório de Produtividade por Clã
-- Objetivo: Saber qual clã está trabalhando mais para merecer mais cerveja.
CREATE OR REPLACE VIEW v_produtividade_cla AS
SELECT c.nome AS cla, COUNT(e.id) AS total_missoes, SUM(e.quantidade_kg) AS total_kg_minerado
FROM clas c
JOIN anoes a ON c.id = a.cla_id
LEFT JOIN extracoes e ON a.id = e.anao_id
GROUP BY c.nome;

-- 2. Ferramentas em Estado Crítico
-- Objetivo: Identificar ferramentas que precisam de reparo imediato (< 30%).
CREATE OR REPLACE VIEW v_ferramentas_criticas AS
SELECT f.nome AS ferramenta, f.durabilidade, a.nome AS dono
FROM ferramentas f
JOIN anoes a ON f.anao_id = a.id
WHERE f.durabilidade < 30;

-- 3. Ranking de Profundidade (Quem cavou "fundo demais")
-- Objetivo: Listar as escavações mais perigosas (profundas).
CREATE OR REPLACE VIEW v_profundidade_extrema AS
SELECT a.nome, e.minerio, e.profundidade_metros
FROM extracoes e
JOIN anoes a ON e.anao_id = a.id
ORDER BY e.profundidade_metros DESC;

-- 4. Censo Demográfico da Fortaleza
-- Objetivo: Contagem de anões e média de habilidade por clã.
CREATE OR REPLACE VIEW v_censo_fortaleza AS
SELECT c.nome AS cla, COUNT(a.id) AS populacao, AVG(a.nivel_habilidade)::NUMERIC(10,1) AS habilidade_media
FROM clas c
JOIN anoes a ON c.id = a.cla_id
GROUP BY c.nome;

-- 5. Visão de Estoque (Usada para Trigger INSTEAD OF)
-- Objetivo: Uma visão simples do estoque para controle de segurança.
CREATE OR REPLACE VIEW v_estoque_seguro AS
SELECT id, nome, estoque_cerveja_litros FROM clas;


-- ==========================================================
-- 3. FUNCTIONS 
-- ==========================================================

-- FUNÇÃO 1: Retorno Simples (INTEGER) - Recebe Argumento
-- Objetivo: Calcular quantos litros de cerveja um clã precisa (10L por anão).
-- OBS: Esta função será chamada dentro de outra (Função 6).
CREATE OR REPLACE FUNCTION calcular_demanda_cerveja(id_cla_alvo INT)
RETURNS NUMERIC AS $$
DECLARE
    qtd_anoes INT;
    demanda_total NUMERIC;
BEGIN
    SELECT COUNT(*) INTO qtd_anoes FROM anoes WHERE cla_id = id_cla_alvo;
    
    -- Regra: Cada anão consome 10 litros
    demanda_total := qtd_anoes * 10.0;
    
    RETURN demanda_total;
END;
$$ LANGUAGE plpgsql;


-- FUNÇÃO 2: Retorno Tipo Complexo (RECORD) - Sem Argumentos
-- Objetivo: Retornar os dados do anão com maior nível de habilidade (O Mestre da Guilda).
CREATE OR REPLACE FUNCTION obter_mestre_guilda()
RETURNS RECORD AS $$
DECLARE
    reg_anao RECORD;
BEGIN
    SELECT * INTO reg_anao FROM anoes ORDER BY nivel_habilidade DESC LIMIT 1;
    RETURN reg_anao;
END;
$$ LANGUAGE plpgsql;


-- FUNÇÃO 3: Retorno VOID - Com Argumento e Estrutura de LOOP (BÔNUS)
-- Objetivo: Simular o desgaste de ferramentas em massa após um terremoto.
-- Reduz durabilidade de todas as ferramentas de um clã.
CREATE OR REPLACE FUNCTION simular_terremoto(id_cla_afetado INT)
RETURNS VOID AS $$
DECLARE
    ferramenta_rec RECORD;
BEGIN
    -- LOOP (Bônus 0.5 ponto): Percorre todas as ferramentas do clã
    FOR ferramenta_rec IN 
        SELECT f.id, f.durabilidade 
        FROM ferramentas f 
        JOIN anoes a ON f.anao_id = a.id 
        WHERE a.cla_id = id_cla_afetado
    LOOP
        -- Atualiza reduzindo 10%
        UPDATE ferramentas 
        SET durabilidade = GREATEST(0, durabilidade - 10)
        WHERE id = ferramenta_rec.id;
    END LOOP;
END;
$$ LANGUAGE plpgsql;


-- FUNÇÃO 4: Retorno TABLE - Com Argumento
-- Objetivo: Relatório de extrações acima de uma certa profundidade.
CREATE OR REPLACE FUNCTION relatorio_profundezas(profundidade_minima INT)
RETURNS TABLE (nome_anao VARCHAR, minerio_achado VARCHAR, profundidade INT) AS $$
BEGIN
    RETURN QUERY 
    SELECT a.nome, e.minerio, e.profundidade_metros
    FROM extracoes e
    JOIN anoes a ON e.anao_id = a.id
    WHERE e.profundidade_metros >= profundidade_minima;
END;
$$ LANGUAGE plpgsql;


-- FUNÇÃO 5: Retorno BOOLEAN - Sem Argumento
-- Objetivo: Verificar se o estoque de cerveja global está crítico (< 100L).
CREATE OR REPLACE FUNCTION alerta_crise_cerveja()
RETURNS BOOLEAN AS $$
DECLARE
    total_estoque NUMERIC;
BEGIN
    SELECT SUM(estoque_cerveja_litros) INTO total_estoque FROM clas;
    
    IF total_estoque < 100 THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END;
$$ LANGUAGE plpgsql;


-- FUNÇÃO 6: Chamada Aninhada e Uso de Exceção
-- Objetivo: Auditoria que verifica se o clã tem cerveja suficiente. Chama a Função 1.
CREATE OR REPLACE FUNCTION auditar_abastecimento(id_cla INT)
RETURNS VARCHAR AS $$
DECLARE
    estoque_atual NUMERIC;
    estoque_necessario NUMERIC;
BEGIN
    SELECT estoque_cerveja_litros INTO estoque_atual FROM clas WHERE id = id_cla;
    
    -- CHAMADA ANINHADA: Usa a função 1 para calcular a necessidade
    estoque_necessario := calcular_demanda_cerveja(id_cla);
    
    -- ESTRUTURA CONDICIONAL E EXCEÇÃO
    IF estoque_atual < estoque_necessario THEN
        RAISE EXCEPTION 'ALERTA DE SOBRIEDADE: O Clã % tem %L, mas precisa de %L!', id_cla, estoque_atual, estoque_necessario;
    ELSE
        RETURN 'Abastecimento OK. Glória aos anões!';
    END IF;
END;
$$ LANGUAGE plpgsql;


-- ==========================================================
-- 3. TRIGGERS  
-- ==========================================================

-- 1. TRIGGER BEFORE INSERT (Validação)
-- Objetivo: Não permite registrar extração de "Adamantina" se o anão tiver habilidade < 10.
-- Levanta Exceção.
CREATE OR REPLACE FUNCTION fn_valida_minerio_raro() RETURNS TRIGGER AS $$
DECLARE
    skill_anao INT;
BEGIN
    SELECT nivel_habilidade INTO skill_anao FROM anoes WHERE id = NEW.anao_id;

    IF NEW.minerio = 'Adamantina' AND skill_anao < 10 THEN
        RAISE EXCEPTION 'Perigo! Apenas Mestres podem minerar Adamantina.';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_adamantina
BEFORE INSERT ON extracoes
FOR EACH ROW EXECUTE FUNCTION fn_valida_minerio_raro();


-- 2. TRIGGER AFTER INSERT (Automação)
-- Objetivo: Após minerar, a ferramenta do anão perde durabilidade automaticamente.
CREATE OR REPLACE FUNCTION fn_desgaste_automatico() RETURNS TRIGGER AS $$
BEGIN
    UPDATE ferramentas 
    SET durabilidade = durabilidade - 1
    WHERE anao_id = NEW.anao_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_desgaste_pos_mineracao
AFTER INSERT ON extracoes
FOR EACH ROW EXECUTE FUNCTION fn_desgaste_automatico();


-- 3. TRIGGER BEFORE UPDATE (Proteção de Dados)
-- Objetivo: Impedir que a durabilidade da ferramenta seja "curada" magicamente (aumentada) sem ser uma troca.
-- Só permite update se o valor novo for menor que o antigo.
CREATE OR REPLACE FUNCTION fn_bloqueia_milagre() RETURNS TRIGGER AS $$
BEGIN
    IF NEW.durabilidade > OLD.durabilidade THEN
        RAISE EXCEPTION 'Ferramentas não se consertam sozinhas! Use a forja.';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_sem_magia
BEFORE UPDATE ON ferramentas
FOR EACH ROW EXECUTE FUNCTION fn_bloqueia_milagre();


-- 4. TRIGGER AFTER DELETE (Auditoria/Log)
-- Objetivo: Quando um anão é deletado da tabela principal, gravar no obituário.
CREATE OR REPLACE FUNCTION fn_registrar_obituario() RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO obituario_log (nome_anao, motivo)
    VALUES (OLD.nome, 'Desapareceu nas profundezas (Deletado do Sistema)');
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_morte
AFTER DELETE ON anoes
FOR EACH ROW EXECUTE FUNCTION fn_registrar_obituario();


-- 5. TRIGGER INSTEAD OF UPDATE (Aplicado na VIEW)
-- Objetivo: Ao tentar atualizar o estoque na VIEW `v_estoque_seguro`, se o valor for negativo, zera o estoque em vez de dar erro, e atualiza a tabela real.
CREATE OR REPLACE FUNCTION fn_ajuste_estoque_seguro() RETURNS TRIGGER AS $$
BEGIN
    IF NEW.estoque_cerveja_litros < 0 THEN
        UPDATE clas SET estoque_cerveja_litros = 0 WHERE id = OLD.id;
    ELSE
        UPDATE clas SET estoque_cerveja_litros = NEW.estoque_cerveja_litros WHERE id = OLD.id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_estoque_view
INSTEAD OF UPDATE ON v_estoque_seguro
FOR EACH ROW EXECUTE FUNCTION fn_ajuste_estoque_seguro();