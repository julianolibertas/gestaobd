drop table logs_produtos;
drop TRIGGER tri_log_produtos on produto; 
drop FUNCTION gera_log_produtos();


-- Criar a tabela de logs de Produtos.
CREATE TABLE IF NOT EXISTS logs_produtos (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    data_alteracao TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    alteracao VARCHAR(10) NOT NULL CHECK (alteracao IN ('INSERT', 'UPDATE', 'DELETE')),
    -- Valores anteriores (OLD)
    produto_id_old INTEGER,
    produto_codigo_old VARCHAR(20),
    produto_nome_old VARCHAR(60),
    produto_valor_old NUMERIC(10, 2),
    produto_ativo_old BOOLEAN,
    produto_data_criacao_old TIMESTAMP,
    produto_data_atualizacao_old TIMESTAMP,
    -- Valores novos (NEW)
    produto_id_new INTEGER,
    produto_codigo_new VARCHAR(20),
    produto_nome_new VARCHAR(60),
    produto_valor_new NUMERIC(10, 2),
    produto_ativo_new BOOLEAN,
    produto_data_criacao_new TIMESTAMP,
    produto_data_atualizacao_new TIMESTAMP
);

-- criando a função que será disparada pela triggers.
CREATE OR REPLACE FUNCTION gera_log_produtos()
RETURNS TRIGGER AS
$$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO logs_produtos (
            alteracao,
            data_alteracao,
            produto_id_new,
            produto_codigo_new,
            produto_nome_new,
            produto_valor_new,
            produto_ativo_new,
            produto_data_criacao_new,
            produto_data_atualizacao_new
        ) VALUES (
            TG_OP,
            NOW(),
            NEW.produto_id,
            NEW.produto_codigo,
            NEW.produto_nome,
            NEW.produto_valor,
            NEW.produto_ativo,
            NEW.produto_data_criacao,
            NEW.produto_data_atualizacao
        );
        RAISE NOTICE 'Insert no log concluído com sucesso!';
        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO logs_produtos (
            alteracao,
            data_alteracao,
            produto_id_old,
            produto_codigo_old,
            produto_nome_old,
            produto_valor_old,
            produto_ativo_old,
            produto_data_criacao_old,
            produto_data_atualizacao_old,
            produto_id_new,
            produto_codigo_new,
            produto_nome_new,
            produto_valor_new,
            produto_ativo_new,
            produto_data_criacao_new,
            produto_data_atualizacao_new
        ) VALUES (
            TG_OP,
            NOW(),
            OLD.produto_id,
            OLD.produto_codigo,
            OLD.produto_nome,
            OLD.produto_valor,
            OLD.produto_ativo,
            OLD.produto_data_criacao,
            OLD.produto_data_atualizacao,
            NEW.produto_id,
            NEW.produto_codigo,
            NEW.produto_nome,
            NEW.produto_valor,
            NEW.produto_ativo,
            NEW.produto_data_criacao,
            NEW.produto_data_atualizacao
        );
        RAISE NOTICE 'Update no log concluído com sucesso!';
        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO logs_produtos (
            alteracao,
            data_alteracao,
            produto_id_old,
            produto_codigo_old,
            produto_nome_old,
            produto_valor_old,
            produto_ativo_old,
            produto_data_criacao_old,
            produto_data_atualizacao_old
        ) VALUES (
            TG_OP,
            NOW(),
            OLD.produto_id,
            OLD.produto_codigo,
            OLD.produto_nome,
            OLD.produto_valor,
            OLD.produto_ativo,
            OLD.produto_data_criacao,
            OLD.produto_data_atualizacao
        );
        RAISE NOTICE 'Delete no log concluído com sucesso!';
        RETURN OLD; -- Obrigatório retornar OLD em operações de DELETE
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

/*
 * 
Comando CREATE TRIGGER para Vincular à Tabela produto
Para finalizar a aula e testar o disparo automático nos três eventos (INSERT, UPDATE, DELETE):
 */

CREATE or replace TRIGGER tri_log_produtos
AFTER INSERT OR UPDATE OR DELETE ON produto
FOR EACH ROW
EXECUTE FUNCTION gera_log_produtos();

-- como apagar uma trigger
DROP TRIGGER tri_log_produtos ON public.produto;


INSERT INTO produto (produto_codigo, produto_nome, produto_valor) VALUES ('P99', 'Suco Natural', 12.00);
select * from logs_produtos;
UPDATE produto SET produto_valor = 14.50 WHERE produto_codigo = 'P99';
select * from logs_produtos;
DELETE FROM produto WHERE produto_codigo = 'P99';
select * from logs_produtos;


-- Visualizando as 3 operações registradas automaticamente
SELECT id, alteracao, produto_valor_old, produto_valor_new, data_alteracao FROM logs_produtos;
-- desativando a trigger 
alter table produto
disable trigger tri_log_produtos;
