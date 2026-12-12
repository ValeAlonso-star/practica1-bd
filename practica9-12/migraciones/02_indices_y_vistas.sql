-- 02_indices_y_vistas.sql
-- Indices y vista de resumen de ventas

CREATE INDEX IF NOT EXISTS idx_venta_idcliente
    ON public.venta (idcliente);

CREATE INDEX IF NOT EXISTS idx_venta_fecha
    ON public.venta (fecha);

CREATE INDEX IF NOT EXISTS idx_detalle_venta_idproducto
    ON public.detalle_venta (idproducto);

CREATE INDEX IF NOT EXISTS idx_compra_idproveedor_fecha
    ON public.compra (idproveedor, fecha);

CREATE OR REPLACE VIEW public.vw_resumen_ventas AS
SELECT
    v.idventa,
    v.idcliente,
    c.nombre AS cliente,
    v.fecha,
    COALESCE(SUM(dv.cantidad * dv.precio), 0.00)::numeric(12,2) AS subtotal_calculado,
    v.total
FROM public.venta v
JOIN public.cliente c
    ON c.idcliente = v.idcliente
LEFT JOIN public.detalle_venta dv
    ON dv.idventa = v.idventa
GROUP BY
    v.idventa,
    v.idcliente,
    c.nombre,
    v.fecha,
    v.total;
