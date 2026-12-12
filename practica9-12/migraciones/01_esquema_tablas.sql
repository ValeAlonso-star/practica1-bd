-- 01_esquema_tablas.sql
-- Creacion de tablas base y tabla de auditoria para boutique_style

CREATE TABLE IF NOT EXISTS public.auditoria_detalle_venta (
    idauditoria serial PRIMARY KEY,
    operacion varchar(10) NOT NULL,
    iddetalleventa integer NOT NULL,
    idventa integer NOT NULL,
    idproducto integer NOT NULL,
    cantidad_anterior integer,
    cantidad_nueva integer,
    precio_anterior numeric(12,2),
    precio_nuevo numeric(12,2),
    fecha_registro timestamp DEFAULT CURRENT_TIMESTAMP
);

