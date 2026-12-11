-- Reconstruccion de las pruebas de registrar_venta.
BEGIN;
DO $$
DECLARE
    nv bigint; nd bigint; v integer; c integer; p integer;
BEGIN
    SELECT COUNT(*) INTO nv FROM public.venta_3fn;
    SELECT COUNT(*) INTO nd FROM public.detalle_venta_3fn;
    SELECT COALESCE(MAX(idventa),0)+1 INTO v FROM public.venta_3fn;
    SELECT MIN(idcliente) INTO c FROM public.cliente_3fn;
    SELECT MIN(idproducto) INTO p FROM public.producto_3fn;
    RAISE NOTICE 'Antes: % ventas y % detalles', nv, nd;
    CALL public.registrar_venta(v, CURRENT_DATE, c, p, 2, 350::numeric);
    IF (SELECT COUNT(*) FROM public.venta_3fn) <> nv+1 OR
       (SELECT COUNT(*) FROM public.detalle_venta_3fn) <> nd+1 OR
       (SELECT importe_total FROM public.venta_3fn WHERE idventa=v) IS DISTINCT FROM 700::numeric THEN
        RAISE EXCEPTION 'FALLO: venta o importe incorrectos';
    END IF;
    RAISE NOTICE 'OK: venta registrada correctamente';
    RAISE NOTICE 'Despues de CALL valido: % ventas y % detalles', nv+1, nd+1;
    BEGIN
        CALL public.registrar_venta(v+1,CURRENT_DATE,c,p,0,350::numeric);
        RAISE EXCEPTION 'FALLO: cantidad invalida aceptada';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM <> 'La cantidad debe ser positiva' THEN RAISE; END IF;
        RAISE NOTICE 'OK: %', SQLERRM;
    END;
    IF (SELECT COUNT(*) FROM public.venta_3fn) <> nv+1 OR
       (SELECT COUNT(*) FROM public.detalle_venta_3fn) <> nd+1 THEN
        RAISE EXCEPTION 'FALLO: datos alterados';
    END IF;
    RAISE NOTICE 'Despues de CALL rechazado: % ventas y % detalles', nv+1, nd+1;
    RAISE NOTICE 'OK: integridad conservada';
END;
$$;
ROLLBACK;
SELECT (SELECT COUNT(*) FROM public.venta_3fn) AS ventas,
       (SELECT COUNT(*) FROM public.detalle_venta_3fn) AS detalles;
SELECT 'Pruebas de registrar_venta superadas' AS resultado;
