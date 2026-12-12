\connect postgres

SELECT pg_terminate_backend(pid)
FROM pg_stat_activity
WHERE datname = 'boutique_style'
  AND pid <> pg_backend_pid();

DROP DATABASE IF EXISTS boutique_style;
CREATE DATABASE boutique_style;

\connect boutique_style

\ir migraciones/00_tablas_y_datos.sql
\ir migraciones/01_esquema_tablas.sql
\ir migraciones/02_indices_y_vistas.sql
\ir migraciones/03_funciones_y_procedimientos.sql
\ir migraciones/04_disparadores.sql

SELECT 'auditoria_detalle_venta' AS tabla, count(*) AS total_renglones FROM public.auditoria_detalle_venta
UNION ALL
SELECT 'cliente_3fn', count(*) FROM public.cliente_3fn
UNION ALL
SELECT 'producto_3fn', count(*) FROM public.producto_3fn
UNION ALL
SELECT 'venta_3fn', count(*) FROM public.venta_3fn
UNION ALL
SELECT 'detalle_venta_3fn', count(*) FROM public.detalle_venta_3fn
ORDER BY tabla;