-- Reconstruccion. Requiere migracion 03-disparadores.sql del equipo.
BEGIN;
DO $$
DECLARE
    registro record; anterior numeric; nueva_venta integer;
    auditoria regclass; antes bigint; despues bigint; producto integer;
BEGIN
    SELECT * INTO registro FROM public.detalle_venta_3fn ORDER BY idventa,idproducto LIMIT 1;
    IF NOT FOUND THEN RAISE EXCEPTION 'Faltan detalles de venta'; END IF;
    SELECT COALESCE(MAX(idventa),0)+1 INTO nueva_venta FROM public.venta_3fn;
    BEGIN
        INSERT INTO public.venta_3fn(idventa,fecha_venta,idcliente)
        VALUES(nueva_venta,CURRENT_DATE+1,(SELECT MIN(idcliente) FROM public.cliente_3fn));
        INSERT INTO public.detalle_venta_3fn(idventa,idproducto,cantidad,precio_unitario)
        VALUES(nueva_venta,registro.idproducto,1,registro.precio_unitario);
        RAISE EXCEPTION 'FALLO: venta futura aceptada';
    EXCEPTION WHEN OTHERS THEN
        IF SQLERRM LIKE 'FALLO:%' OR (SQLERRM NOT ILIKE '%fecha%' AND SQLERRM NOT ILIKE '%futur%') THEN RAISE; END IF;
        RAISE NOTICE 'OK: BEFORE rechazo la venta futura';
    END;
    SELECT c.oid::regclass INTO auditoria FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
    WHERE n.nspname='public' AND c.relkind='r' AND c.relname ILIKE '%auditor%'
    ORDER BY (c.relname ILIKE '%producto%') DESC,c.relname LIMIT 1;
    IF auditoria IS NULL THEN RAISE EXCEPTION 'FALLO: no se encontro tabla de auditoria'; END IF;
    SELECT MIN(idproducto) INTO producto FROM public.producto_3fn;
    EXECUTE format('SELECT COUNT(*) FROM %s',auditoria) INTO antes;
    UPDATE public.producto_3fn SET color_producto=color_producto WHERE idproducto=producto;
    EXECUTE format('SELECT COUNT(*) FROM %s',auditoria) INTO despues;
    IF despues<>antes THEN RAISE EXCEPTION 'FALLO: auditoria sin cambios'; END IF;
    RAISE NOTICE 'OK: sin cambios no hay auditoria';
    UPDATE public.producto_3fn SET color_producto=CASE WHEN color_producto='Azul' THEN 'Rojo' ELSE 'Azul' END WHERE idproducto=producto;
    EXECUTE format('SELECT COUNT(*) FROM %s',auditoria) INTO despues;
    IF despues<>antes+1 THEN RAISE EXCEPTION 'FALLO: cambio sin auditoria'; END IF;
    RAISE NOTICE 'OK: cambio registrado en auditoria';
    SELECT importe_total INTO anterior FROM public.venta_3fn WHERE idventa=registro.idventa;
    UPDATE public.detalle_venta_3fn SET cantidad=cantidad+1
    WHERE idventa=registro.idventa AND idproducto=registro.idproducto;
    IF (SELECT importe_total FROM public.venta_3fn WHERE idventa=registro.idventa)
        IS DISTINCT FROM anterior+registro.precio_unitario THEN
        RAISE EXCEPTION 'FALLO: importe derivado';
    END IF;
    RAISE NOTICE 'OK: detalle valido aceptado';
    RAISE NOTICE 'OK: importe actualizado correctamente';
END;
$$;
ROLLBACK;
SELECT 'Pruebas de disparadores superadas' AS resultado;
