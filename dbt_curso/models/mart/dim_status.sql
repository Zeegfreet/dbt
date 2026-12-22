SELECT DISTINCT
s.status, s.descricao
FROM public.fct_pedidos p
LEFT JOIN public.status_mapeamento s
ON p.status = s.status