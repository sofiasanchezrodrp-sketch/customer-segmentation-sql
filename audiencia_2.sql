-- Audiencia 2: Holiday High Spenders
-- Clientes con gasto acumulado >= 500
-- entre 2024-11-01 y 2024-12-31

WITH pedidos_navidad AS (
  -- órdenes válidas en el periodo y no canceladas
  SELECT
    o.order_id,
    o.customer_id
  FROM
   `mda-madrid-439606.business_case.orders` AS o
  WHERE
    o.is_cancelled = FALSE
    AND o.order_date BETWEEN DATE '2024-11-01' AND DATE '2024-12-31' 
),

gastos_por_cliente AS(
  SELECT
    ho.customer_id,
    SUM(oi.line_total) AS gasto_total
  FROM
    pedidos_navidad AS ho
  JOIN
    `mda-madrid-439606.business_case.order_items` AS oi
  ON
    ho.order_id = oi.order_id
  GROUP BY
    ho.customer_id
)

-- Clientes cuyo gasto total es mayor o igual a 500
SELECT
  customer_id 
FROM 
  gastos_por_cliente
WHERE
  gasto_total >= 500
ORDER BY
  customer_id;

-- Cómo repetirla mes a mes:
-- - Dado que el periodo de análisis está fijado a una campaña concreta
--   (nov-dic 2024), la lógica de fechas no cambia mes a mes.
-- - Sin embargo, la consulta puede integrarse en un proceso mensual que
--   se ejecute de forma automática (por ejemplo, como parte de un pipeline
--   que recalcula todos los segmentos y vuelve a exportar la lista de
--   customer_id de high spenders de esa campaña.