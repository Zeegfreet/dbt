WITH SELECT_PRODUTOS AS (
  SELECT
    id_produto
    ,TRIM(nome_produto) AS nome_produto
    ,LOWER(TRIM(categoria)) AS categoria
    ,CAST(TRIM(REPLACE(LOWER(TRIM(preco_unitario)),'r$','')) AS NUMERIC) AS preco_unitario
    ,CASE
       WHEN LOWER(TRIM(ativo)) IN ('sim', 's', '1', 'true') THEN TRUE
       WHEN LOWER(TRIM(ativo)) IN ('nao', 'não', 'n', '0', 'false') THEN FALSE
       ELSE FALSE
     END AS ativo
  FROM raw.produtos
)
SELECT
  id_produto,
  nome_produto,
  categoria,
  CASE WHEN preco_unitario IS NULL THEN 0 ELSE preco_unitario END AS preco_unitario,
  ativo
FROM SELECT_PRODUTOS