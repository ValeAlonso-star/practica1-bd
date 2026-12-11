-- Evidencia manual. Ejecutar en psql como postgres.
-- El ERROR 42501 del UPDATE es intencional; no usar como prueba CI.
\set ON_ERROR_STOP off
SELECT has_table_privilege('boutique_app_44','public.producto_3fn','SELECT') AS lectura,
       has_table_privilege('boutique_app_44','public.producto_3fn','INSERT') AS insercion,
       has_table_privilege('boutique_app_44','public.producto_3fn','UPDATE') AS actualizacion,
       has_table_privilege('boutique_app_44','public.producto_3fn','DELETE') AS eliminacion,
       has_function_privilege('boutique_app_44','public.actualizar_color_producto(integer,text)','EXECUTE') AS ejecutar;
BEGIN;
SET LOCAL ROLE boutique_app_44;
SELECT CURRENT_USER AS rol_activo;
SELECT idproducto,nombre_producto,color_producto FROM public.producto_3fn WHERE idproducto=10;
CALL public.actualizar_color_producto(10,'Azul');
SELECT idproducto,nombre_producto,color_producto FROM public.producto_3fn WHERE idproducto=10;
ROLLBACK;
BEGIN;
SET LOCAL ROLE boutique_app_44;
SELECT CURRENT_USER AS rol_activo;
UPDATE public.producto_3fn SET color_producto='Rojo' WHERE idproducto=10;
ROLLBACK;
SELECT CURRENT_USER AS rol_activo;
SELECT idproducto,nombre_producto,color_producto FROM public.producto_3fn WHERE idproducto=10;
