-- 03_funciones_y_procedimientos.sql
-- Funciones disparadoras y procedimiento almacenado

CREATE OR REPLACE FUNCTION public.fn_validar_detalle_venta()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.cantidad IS NULL OR NEW.cantidad <= 0 THEN
        RAISE EXCEPTION 'La cantidad en detalle_venta debe ser mayor que cero';
    END IF;

    IF NEW.precio IS NULL OR NEW.precio < 0 THEN
        RAISE EXCEPTION 'El precio en detalle_venta no puede ser negativo';
    END IF;

    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.fn_actualizar_total_venta()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_idventa integer;
    v_total numeric(12,2);
BEGIN
    v_idventa := COALESCE(NEW.idventa, OLD.idventa);

    SELECT COALESCE(SUM(cantidad * precio), 0.00)::numeric(12,2)
      INTO v_total
      FROM public.detalle_venta
     WHERE idventa = v_idventa;

    UPDATE public.venta
       SET total = v_total
     WHERE idventa = v_idventa;

    RETURN COALESCE(NEW, OLD);
END;
$$;

CREATE OR REPLACE FUNCTION public.fn_auditar_detalle_venta()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO public.auditoria_detalle_venta (
            operacion, iddetalleventa, idventa, idproducto,
            cantidad_anterior, cantidad_nueva, precio_anterior, precio_nuevo
        )
        VALUES (
            'INSERT', NEW.iddetalleventa, NEW.idventa, NEW.idproducto,
            NULL, NEW.cantidad, NULL, NEW.precio
        );
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO public.auditoria_detalle_venta (
            operacion, iddetalleventa, idventa, idproducto,
            cantidad_anterior, cantidad_nueva, precio_anterior, precio_nuevo
        )
        VALUES (
            'UPDATE', NEW.iddetalleventa, NEW.idventa, NEW.idproducto,
            OLD.cantidad, NEW.cantidad, OLD.precio, NEW.precio
        );
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO public.auditoria_detalle_venta (
            operacion, iddetalleventa, idventa, idproducto,
            cantidad_anterior, cantidad_nueva, precio_anterior, precio_nuevo
        )
        VALUES (
            'DELETE', OLD.iddetalleventa, OLD.idventa, OLD.idproducto,
            OLD.cantidad, NULL, OLD.precio, NULL
        );
        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$;

CREATE OR REPLACE PROCEDURE public.sp_recalcular_total_venta(p_idventa integer)
LANGUAGE plpgsql
AS $$
DECLARE
    v_total numeric(12,2);
BEGIN
    SELECT COALESCE(SUM(cantidad * precio), 0.00)::numeric(12,2)
      INTO v_total
      FROM public.detalle_venta
     WHERE idventa = p_idventa;

    UPDATE public.venta
       SET total = v_total
     WHERE idventa = p_idventa;
END;
$$;
