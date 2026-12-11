-- Ejecutar como postgres en boutique_2_2 despues de 04-procedimientos.sql.
-- Adaptacion de integracion: permite que el procedimiento y roles ya existan.
-- Requiere public.producto_3fn ya creada.
\set ON_ERROR_STOP on
BEGIN;
DO $$ BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='boutique_app_44') THEN
        CREATE ROLE boutique_app_44 NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='boutique_proc_44') THEN
        CREATE ROLE boutique_proc_44 NOLOGIN;
    END IF;
END $$;
GRANT USAGE ON SCHEMA public TO boutique_app_44, boutique_proc_44;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.producto_3fn TO boutique_app_44;
GRANT SELECT (idproducto), UPDATE (color_producto)
ON public.producto_3fn TO boutique_proc_44;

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
GRANT CREATE ON SCHEMA public TO boutique_proc_44;
ALTER PROCEDURE public.actualizar_color_producto(INTEGER, TEXT) OWNER TO boutique_proc_44;
REVOKE CREATE ON SCHEMA public FROM boutique_proc_44;
REVOKE INSERT, UPDATE, DELETE ON public.producto_3fn FROM boutique_app_44;
GRANT EXECUTE ON PROCEDURE public.actualizar_color_producto(INTEGER, TEXT) TO boutique_app_44;
COMMIT;
