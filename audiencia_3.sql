-- Audiencia 3 Bulk Buyers
-- Clientes que, en los últimos 12 meses, tienen al menos una orden donde
-- - compran 10 o más productos distintos, o
-- - compran 100 o más unidades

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

-- Métricas por orden: nº productos distintos y unidades totales

metricas_por_orden AS (
  SELECT
    o12.order_id,
    o12.customer_id,
    COUNT(DISTINCT oi.product_id) AS num_productos_distintos,
    SUM(oi.quantity) AS unidades_totales
  FROM
    ordenes_12m AS o12
  JOIN
    `mda-madrid-439606.business_case.order_items` AS oi
  ON
    o12.order_id = oi.order_id
  GROUP BY
    o12.order_id,
    o12.customer_id
),

-- Órdenes que cumplen la condición de Bulk

ordenes_bulk AS (
  SELECT
    customer_id
  FROM
    metricas_por_orden
  WHERE
    num_productos_distintos >= 10
    OR unidades_totales >= 100
)

-- Resultado final: clientes al menos con una orden bulk

SELECT DISTINCT
    customer_id
FROM
  ordenes_bulk
ORDER BY
  customer_id;

-- Cómo repetirla mes a mes:
-- - La ventana de "últimos 12 meses" se calcula en función de la fecha de
--   corte definida en ventana_fechas. Para recalcular el segmento cada mes,
--   basta con actualizar esa fecha de corte (por ejemplo, usando el último
--   día del mes a analizar).

-- Nota sobre el criterio:
-- En esta consulta se utiliza COUNT(DISTINCT product_id) para calcular
-- el número de productos distintos de cada orden. Esto incluye productos
-- con cantidades negativas (devoluciones), porque la definición del
-- segmento no especifica excluirlos y porque la presencia del producto en
-- la orden representa interacción del cliente con ese ítem.

  