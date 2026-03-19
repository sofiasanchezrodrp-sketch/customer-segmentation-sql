-- Audiencia 5
-- Clientes cuyo país NO es 'United Kingdom'
-- y que tienen al menos 2 órdenes en los últimos 12 meses

WITH ventana_fechas AS(
  SELECT
    DATE '2025-10-31' AS fecha_corte,
    DATE_SUB(DATE '2025-10-31', INTERVAL 12 MONTH) AS inicio_12m
),

-- A) Clientes cross-border (país distinto de United Kingdom)

clientes_cross_border AS (
  SELECT
      c.customer_id
  FROM
    `mda-madrid-439606.business_case.customers` AS c
  JOIN
    `mda-madrid-439606.business_case.countries` AS co
  ON
    c.country_id = co.country_id
  WHERE
    co.country_name != 'United Kingdom'
),

-- B) Órdenes válidas en los últimos 12 meses (no cancelados)

ordenes_12m AS(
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

-- Órdenes de clientes cross-border en ese periodo

ordenes_cross_border AS(
  SELECT
    o12.order_id,
    o12.customer_id
  FROM
    ordenes_12m AS o12
  JOIN
    clientes_cross_border AS cb
  ON
    o12.customer_id = cb.customer_id
),

-- C) Recuento de órdenes por cliente en los últimos 12 meses

recuento_ordenes_cross_border AS(
  SELECT
    customer_id,
    COUNT(DISTINCT order_id) AS num_ordenes_12m
  FROM
    ordenes_cross_border
  GROUP BY
    customer_id
)

-- Resultado final: clientes cross-border con al menos dos órdenes en el periodo

SELECT
  customer_id
FROM
  recuento_ordenes_cross_border
WHERE
  num_ordenes_12m >= 2
ORDER BY
  customer_id;

-- Cómo repetirla mes a mes:
-- - La ventana de 12 meses se define en función de la fecha de corte
--   especificada en ventana_fechas. Para recalcular este segmento cada mes,
--   basta con actualizar dicha fecha de corte.