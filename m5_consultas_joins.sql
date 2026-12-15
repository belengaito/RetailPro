
-- PRE-ENTREGA 5 - CONSULTAS CON JOINS
-- Proyecto: RetailPro
-- Motor: SQL Server

USE Ventas_Tech_DB;
GO

-- =====================================================
-- CONSULTA 1: VISTA BASE DEL PROYECTO (INNER JOIN)
-- Propósito: integrar ventas, clientes, productos,
-- categorías y ciudad para alimentar Power BI.
-- =====================================================

SELECT
    v.fecha_venta,
    c.id_cliente,
    c.nombre AS nombre_cliente,
    c.ciudad,
    p.nombre_producto,
    cat.nombre_categoria,
    v.cantidad,
    v.precio_unitario,
    (v.cantidad * v.precio_unitario) AS total_venta
FROM ventas v
INNER JOIN clientes c
    ON v.id_cliente = c.id_cliente
INNER JOIN productos p
    ON v.id_producto = p.id_producto
INNER JOIN categorias cat
    ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta;

-- Hallazgo: las 10 ventas registradas se integran con
-- los datos de clientes, productos, categorías y ciudades.
-- Esta vista permite analizar facturación por producto,
-- categoría y ubicación geográfica.


-- =====================================================
-- CONSULTA 2: CLIENTES SIN VENTAS (LEFT JOIN)
-- Propósito: detectar clientes que nunca compraron
-- para identificar oportunidades de contacto de CRM.
-- =====================================================

SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes c
LEFT JOIN ventas v
    ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;

-- Hallazgo: no aparecieron clientes sin compras.
-- Los cinco clientes registrados realizaron al menos
-- una compra; CRM puede enfocar sus acciones en fidelización.


-- =====================================================
-- CONSULTA 3: PRODUCTOS SIN VENTAS (LEFT JOIN)
-- Propósito: identificar productos del catálogo
-- que todavía no registraron movimientos comerciales.
-- =====================================================

SELECT
    p.nombre_producto,
    cat.nombre_categoria,
    p.precio
FROM productos p
INNER JOIN categorias cat
    ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas v
    ON p.id_producto = v.id_producto
WHERE v.id_venta IS NULL;

-- Hallazgo: no aparecieron productos sin ventas.
-- Los seis productos del catálogo registraron movimientos;
-- el área de producto puede analizar su desempeño comercial.


-- =====================================================
-- CONSULTA 4: CONSOLIDADO POR ORIGEN (UNION ALL)
-- Propósito: comparar la facturación de dos períodos
-- de ventas identificados mediante valores literales.
-- =====================================================

SELECT
    canal,
    SUM(total) AS total_canal
FROM (
    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Primer período' AS canal
    FROM ventas
    WHERE fecha_venta >= '2024-03-01'
      AND fecha_venta <= '2024-03-10'

    UNION ALL

    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Segundo período' AS canal
    FROM ventas
    WHERE fecha_venta >= '2024-03-11'
      AND fecha_venta <= '2024-03-31'
) AS consolidado
GROUP BY canal
ORDER BY canal;

-- Hallazgo: el primer período facturó $3.620 y el
-- segundo período $2.824. El primer período generó
-- $796 más que el segundo.
