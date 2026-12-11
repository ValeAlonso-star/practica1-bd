BEGIN;
SET LOCAL ROLE boutique_app_44;
DO $$
BEGIN
    CALL public.actualizar_color_producto(10, 'Azul');
    IF (SELECT color_producto FROM public.producto_3fn WHERE idproducto=10)
        IS DISTINCT FROM 'Azul' THEN
        RAISE EXCEPTION 'FALLO: procedimiento';
    END IF;
    RAISE NOTICE 'OK: CALL autorizado';
    BEGIN
        UPDATE public.producto_3fn SET color_producto='Rojo' WHERE idproducto=10;
        RAISE EXCEPTION 'FALLO: escritura directa permitida';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'OK: UPDATE directo rechazado';
    END;
END;
$$;
ROLLBACK;
SELECT 'Prueba 4.4 superada' AS resultado;
