-- Audiencia 1: Dormant Clients
-- Clientes con compras entre 6–18 meses atrás
-- pero sin compras en los últimos 6 meses

WITH ventana_fechas AS (
    SELECT
      DATE '2025-10-31' AS fecha_corte,
      DATE_SUB(DATE '2025-10-31', INTERVAL 6 MONTH)  AS ultimos_6_meses,
      DATE_SUB(DATE '2025-10-31', INTERVAL 18 MONTH) AS ultimos_18_meses
),

-- Clientes con compras entre 6 y 18 meses
activos_6_18 AS (
    SELECT DISTINCT
        o.customer_id
    FROM 
        `mda-madrid-439606.business_case.orders` AS o
    JOIN
        ventana_fechas d ON TRUE
    WHERE
        o.is_cancelled = FALSE
        AND o.order_date >= d.ultimos_18_meses   -- hace 18 meses
        AND o.order_date <  d.ultimos_6_meses    -- hasta justo antes de los 6 meses
),

-- Clientes con compras recientes (últimos 6 meses)
clientes_recientes AS (
  SELECT DISTINCT
    o.customer_id
  FROM 
    `mda-madrid-439606.business_case.orders` AS o
  JOIN
    ventana_fechas d ON TRUE
  WHERE
    o.is_cancelled = FALSE
    AND o.order_date >= d.ultimos_6_meses
    AND o.order_date <= d.fecha_corte
)

SELECT DISTINCT
  a.customer_id
FROM 
  activos_6_18 AS a
LEFT JOIN
  clientes_recientes AS r
  ON a.customer_id = r.customer_id
WHERE r.customer_id IS NULL
ORDER BY
  a.customer_id;

-- Cómo repetirla mes a mes:
-- - Basta con actualizar la fecha de corte definida en ventana_fechas
--   (por ejemplo, cambiando DATE '2025-10-31' por el último día del mes
--   que se quiera analizar).