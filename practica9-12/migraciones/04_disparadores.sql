-- 04_disparadores.sql
-- Disparadores sobre public.detalle_venta

DROP TRIGGER IF EXISTS trg_actualizar_total_venta ON public.detalle_venta;
CREATE TRIGGER trg_actualizar_total_venta
AFTER INSERT OR DELETE OR UPDATE ON public.detalle_venta
FOR EACH ROW
EXECUTE FUNCTION public.fn_actualizar_total_venta();

DROP TRIGGER IF EXISTS trg_auditar_detalle_venta ON public.detalle_venta;
CREATE TRIGGER trg_auditar_detalle_venta
AFTER INSERT OR DELETE OR UPDATE ON public.detalle_venta
FOR EACH ROW
EXECUTE FUNCTION public.fn_auditar_detalle_venta();

DROP TRIGGER IF EXISTS trg_validar_detalle_venta ON public.detalle_venta;
CREATE TRIGGER trg_validar_detalle_venta
BEFORE INSERT OR UPDATE OF cantidad, precio ON public.detalle_venta
FOR EACH ROW
EXECUTE FUNCTION public.fn_validar_detalle_venta();
