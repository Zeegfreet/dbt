{{ config(materialized='table') }}
SELECT
    cli.id_cliente
	,TRIM(cli.nome_completo) AS nome_completo
	,NULLIF(LOWER(TRIM(cli.email)),'') AS email
	,CASE
	    WHEN TRIM(cli.data_cadastro) ~ '^\d{4}-\d{2}-\d{2}$'
	        THEN TO_DATE(TRIM(cli.data_cadastro), 'YYYY-MM-DD')
	    WHEN TRIM(cli.data_cadastro) ~ '^\d{4}/\d{2}/\d{2}$'
	        THEN TO_DATE(TRIM(cli.data_cadastro), 'YYYY/MM/DD')
	    WHEN TRIM(cli.data_cadastro) ~ '^\d{2}-\d{2}-\d{4}$'
	        THEN TO_DATE(TRIM(cli.data_cadastro), 'DD-MM-YYYY')
	END AS data_cadastro
	,LOWER(TRIM(cli.cidade)) AS cidade
	,UPPER(TRIM(cli.estado)) AS estado
	,CASE
		WHEN NULLIF(TRIM(cli.email), '') ISNULL THEN 1
		ELSE 0
	END AS fl_email_nulo
FROM
    raw.clientes AS cli