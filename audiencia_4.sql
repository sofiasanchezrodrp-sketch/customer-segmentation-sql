-- Audiencia 4: One Time Buyers
-- Clientes que han realizado exactamente 1 orden
-- en los últimos 12 meses (respecto a 2025-10-31)

WITH ventana_fechas AS (
  SELECT
      DATE '2025-10-31' AS fecha_corte,
      DATE_SUB(DATE '2025-10-31', INTERVAL 12 MONTH) AS inicio_12m
),

-- Órdenes válidas en los últimos 12 meses (no canceladas)

ordenes_12m AS (
  SELECT
    o.order_id,
    o.customer_id
  FROM
    `mda-madrid-439606.business_case.orders` AS o
  JOIN
    ventana_fechas AS v ON TRUE
  WHERE
    o.is_cancelled = FALSE
    AND o.order_date >= v.inicio_12m
    AND o.order_date <= v.fecha_corte
),

-- Recuento de órdenes por cliente en el periodo

recuento_ordenes_cliente AS(
  SELECT
    customer_id,
    COUNT(DISTINCT order_id) AS num_ordenes_12m
  FROM
    ordenes_12m
  GROUP BY
    customer_id
)

-- Resultado final: clientes con exactamente 1 orden en los últimos 12 meses

SELECT
  customer_id
FROM
 recuento_ordenes_cliente
WHERE
  num_ordenes_12m = 1
ORDER BY
  customer_id;

-- Cómo repetirla mes a mes:
-- - La ventana de 12 meses se construye a partir de la fecha de corte en
--   ventana_fechas. Para recalcular el segmento mensualmente, solo es
--   necesario actualizar esa fecha de corte.