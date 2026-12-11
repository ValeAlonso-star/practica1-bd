-- Reconstruccion del codigo de la sesion local; requiere tablas y migraciones previas.
BEGIN;
CREATE OR REPLACE PROCEDURE public.registrar_venta(
    p_idventa INTEGER, p_fecha DATE, p_idcliente INTEGER,
    p_idproducto INTEGER, p_cantidad INTEGER, p_precio NUMERIC
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        RAISE EXCEPTION 'La cantidad debe ser positiva';
    END IF;
    IF p_precio IS NULL OR p_precio <= 0 THEN
        RAISE EXCEPTION 'El precio debe ser positivo';
    END IF;
    IF p_fecha IS NULL OR p_fecha > CURRENT_DATE THEN
        RAISE EXCEPTION 'La fecha de venta no es valida';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM public.cliente_3fn WHERE idcliente=p_idcliente) THEN
        RAISE EXCEPTION 'El cliente no existe';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM public.producto_3fn WHERE idproducto=p_idproducto) THEN
        RAISE EXCEPTION 'El producto no existe';
    END IF;
    INSERT INTO public.venta_3fn (idventa, fecha_venta, idcliente)
    VALUES (p_idventa, p_fecha, p_idcliente);
    INSERT INTO public.detalle_venta_3fn (idventa, idproducto, cantidad, precio_unitario)
    VALUES (p_idventa, p_idproducto, p_cantidad, p_precio);
END;
$$;
CREATE OR REPLACE PROCEDURE public.actualizar_color_producto(p_idproducto INTEGER, p_color TEXT)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO pg_catalog, pg_temp
AS $$
BEGIN
    IF p_color IS NULL OR TRIM(p_color) = '' THEN
        RAISE EXCEPTION 'El color no puede estar vacio';
    END IF;
    UPDATE public.producto_3fn
    SET color_producto = TRIM(p_color)
    WHERE idproducto = p_idproducto;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'El producto no existe';
    END IF;
END;
$$;
REVOKE ALL ON PROCEDURE public.actualizar_color_producto(INTEGER, TEXT) FROM PUBLIC;

COMMIT;
