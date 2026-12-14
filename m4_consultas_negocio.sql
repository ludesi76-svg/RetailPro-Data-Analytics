-- ============================================================================
-- CODERHOUSE | DATA ANALYTICS & BUSINESS INTELLIGENCE — MÓDULO 4
-- Pre-entrega 4: Consultas SQL de negocio (Proyecto RetailPro)
-- Base de datos: Ventas_Tech_DB (SQL Server)
-- Alumna: Lucía Desiderioscioli
-- ============================================================================

USE Ventas_Tech_DB;
GO

-- ----------------------------------------------------------------------------
-- Consulta 1 — Resumen ejecutivo mensual
-- Total facturado, cantidad de pedidos y ticket promedio agrupados por mes.
-- ----------------------------------------------------------------------------
SELECT 
    MONTH(fecha_venta) AS mes,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_facturado,
    AVG(cantidad * precio_unitario) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;
GO

-- ----------------------------------------------------------------------------
-- Consulta 2 — Ranking de productos
-- Top 5 de id_producto por total facturado, mostrando unidades vendidas y
-- facturación generada.
-- ----------------------------------------------------------------------------
SELECT TOP 5
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;
GO

-- ----------------------------------------------------------------------------
-- Consulta 3 — Clientes recurrentes
-- Clientes (id_cliente) con más de un pedido, mostrando cantidad de pedidos
-- y total gastado.
-- ----------------------------------------------------------------------------
SELECT 
    id_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;
GO

-- ----------------------------------------------------------------------------
-- Consulta 4 — Productos por encima / por debajo del promedio
-- Total facturado por id_producto comparado contra el promedio de facturación
-- por producto (calculado sobre los totales agrupados mediante CTE).
-- ----------------------------------------------------------------------------
WITH facturacion_por_producto AS (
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
        WHEN total_facturado > (SELECT AVG(total_facturado) FROM facturacion_por_producto) 
            THEN 'Por encima'
        ELSE 'Por debajo'
    END AS rendimiento_vs_promedio
FROM facturacion_por_producto
ORDER BY total_facturado DESC;
GO

-- ============================================================================
-- BLOQUE DE CIERRE: HALLAZGOS CLAVE DEL ANÁLISIS COMERCIAL
-- ============================================================================
-- 1. Concentración de facturación en artículos de alto ticket: El ranking de
--    productos evidencia que una minoría de ítems de mayor precio unitario
--    lidera el total facturado y supera el promedio por producto, mientras que
--    los accesorios de bajo costo quedan por debajo de la media pese a su rotación.
-- 2. Base de clientes recurrentes con alto impacto en ingresos: Los clientes
--    que realizaron más de un pedido en el período (HAVING COUNT(*) > 1)
--    representan un núcleo clave de recompra, aportando un gasto acumulado
--    significativamente superior al ticket promedio de una transacción aislada.
-- 3. Oportunidad de seguimiento temporal y expansión de mix: Dado que el
--    volumen actual se concentra íntegramente en marzo de 2024 (mes 3), este
--    resumen ejecutivo establece la línea base de facturación y ticket promedio
--    para evaluar la evolución intermensual y detectar caídas de margen en Power BI.
