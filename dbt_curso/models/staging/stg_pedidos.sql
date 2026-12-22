{{ config(materialized='table') }}
WITH SELECT_PEDIDOS AS (
    SELECT
        id_pedido,
        id_cliente,
        CASE
            WHEN data_pedido ~ '^\d{4}[-/]\d{2}[-/]\d{2}$' THEN TO_DATE(REPLACE(data_pedido, '/', '-'), 'YYYY-MM-DD')
            WHEN data_pedido ~ '^\d{2}[-/]\d{2}[-/]\d{4}$' THEN TO_DATE(REPLACE(data_pedido, '/', '-'), 'DD-MM-YYYY')
            ELSE NULL
        END AS data_pedido,
        CASE
            WHEN status IS NULL OR TRIM(status) = '' THEN 'undefined'
            WHEN LOWER(TRIM(status)) IN ('canceled', 'cancelled') THEN 'canceled'
            WHEN LOWER(TRIM(status)) IN ('completed', 'complete') THEN 'completed'
            ELSE LOWER(TRIM(status))
        END AS status,
        CASE
            WHEN forma_pagamento IS NULL OR TRIM(forma_pagamento) = '' THEN 'undefined'
            WHEN LOWER(REPLACE(TRIM(forma_pagamento), ' ', '')) IN ('credit_card', 'creditcard') THEN 'credit_card'
            ELSE LOWER(TRIM(forma_pagamento))
        END AS forma_pagamento
    FROM raw.pedidos
)
SELECT
    id_pedido,
    id_cliente,
    COALESCE(data_pedido, DATE '1900-01-01') AS data_pedido,
    status,
    forma_pagamento
FROM SELECT_PEDIDOS