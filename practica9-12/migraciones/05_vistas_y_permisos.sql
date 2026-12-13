-- 1. Vista de reporte (reunión de 4 tablas: venta_3fn, cliente_3fn, detalle_venta_3fn, producto_3fn)
CREATE OR REPLACE VIEW public.vw_reporte_ventas AS
SELECT
    v.idventa,
    v.fecha,
    c.nombre_cliente,
    c.apellidos_cliente,
    p.nombre_producto,
    p.color_producto,
    dv.cantidad,
    dv.precio_unitario,
    (dv.cantidad * dv.precio_unitario)::numeric(12,2) AS importe_renglon
FROM public.venta_3fn v
JOIN public.cliente_3fn c
    ON c.idcliente = v.idcliente
JOIN public.detalle_venta_3fn dv
    ON dv.idventa = v.idventa
JOIN public.producto_3fn p
    ON p.idproducto = dv.idproducto;

-- 2. Vista de seguridad (omite correo_cliente y telefono_cliente)
CREATE OR REPLACE VIEW public.vw_clientes_seguridad AS
SELECT
    c.idcliente,
    c.nombre_cliente,
    c.apellidos_cliente
FROM public.cliente_3fn c;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_consulta_p4') THEN
        CREATE ROLE rol_consulta_p4 LOGIN;
    END IF;
END
$$;

GRANT USAGE ON SCHEMA public TO rol_consulta_p4;
GRANT SELECT ON public.vw_clientes_seguridad TO rol_consulta_p4;
REVOKE ALL ON public.cliente_3fn FROM rol_consulta_p4;

-- 3. Vista sobre una sola tabla para probar UPDATE
CREATE OR REPLACE VIEW public.vw_productos_edicion AS
SELECT
    idproducto,
    nombre_producto,
    color_producto
FROM public.producto_3fn;
SELECT * FROM tabla_inexistente_ci;