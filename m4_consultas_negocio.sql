
-- PRE-ENTREGA 4 - CONSULTAS SQL DE NEGOCIO
-- Proyecto: RetailPro
-- Motor: SQL Server

USE Ventas_Tech_DB;
GO

-- =====================================================
-- CONSULTA 1: RESUMEN EJECUTIVO MENSUAL
-- =====================================================

SELECT
    MONTH(fecha_venta) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(*) AS cantidad_pedidos,
    AVG(cantidad * precio_unitario) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;


-- =====================================================
-- CONSULTA 2: TOP 5 PRODUCTOS POR FACTURACION
-- =====================================================

SELECT TOP 5
    v.id_producto,
    p.nombre_producto,
    SUM(v.cantidad) AS unidades_vendidas,
    SUM(v.cantidad * v.precio_unitario) AS total_facturado
FROM ventas v
INNER JOIN productos p
    ON v.id_producto = p.id_producto
GROUP BY
    v.id_producto,
    p.nombre_producto
ORDER BY total_facturado DESC;


-- =====================================================
-- CONSULTA 3: CLIENTES RECURRENTES
-- =====================================================

SELECT
    id_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY cantidad_pedidos DESC;


-- =====================================================
-- CONSULTA 4: PRODUCTOS POR ENCIMA O DEBAJO DEL PROMEDIO
-- =====================================================

WITH total_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)

SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado >
            (SELECT AVG(total_facturado)
             FROM total_por_producto)
        THEN 'Por encima'
        ELSE 'Por debajo'
    END AS comparacion_promedio
FROM total_por_producto
ORDER BY total_facturado DESC;


-- =====================================================
-- HALLAZGOS DEL ANALISIS
-- =====================================================

-- 1. En marzo de 2024 se facturaron $6.444 en 10 pedidos,
--    con un ticket promedio de $644,40.

-- 2. El producto Laptop Pro 15 fue el de mayor facturacion,
--    con $3.600 generados por 3 unidades vendidas.

-- 3. Los cinco clientes realizaron 2 pedidos cada uno,
--    por lo que todos califican como clientes recurrentes.
