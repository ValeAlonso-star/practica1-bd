-- 02-esquema-3fn.sql: Expone las relaciones normalizadas con los nombres esperados por las consultas de la Parte 2

DROP TABLE IF EXISTS detalle_venta_3fn CASCADE;
DROP TABLE IF EXISTS venta_3fn CASCADE;
DROP TABLE IF EXISTS producto_3fn CASCADE;
DROP TABLE IF EXISTS cliente_3fn CASCADE;

CREATE TABLE cliente_3fn (
    idcliente      INT PRIMARY KEY,
    nombre_cliente VARCHAR(100) NOT NULL,
    correo_cliente VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE producto_3fn (
    idproducto      INT PRIMARY KEY,
    nombre_producto VARCHAR(100) NOT NULL,
    color_producto  VARCHAR(40) NOT NULL
);

CREATE TABLE venta_3fn (
    idventa   INT PRIMARY KEY,
    fecha     DATE NOT NULL,
    idcliente INT NOT NULL REFERENCES cliente_3fn(idcliente)
);

CREATE TABLE detalle_venta_3fn (
    id_renglon      INT PRIMARY KEY,
    idventa         INT NOT NULL REFERENCES venta_3fn(idventa),
    idproducto      INT NOT NULL REFERENCES producto_3fn(idproducto),
    cantidad        INT NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMERIC(10, 2) NOT NULL CHECK (precio_unitario >= 0)
);

INSERT INTO cliente_3fn (idcliente, nombre_cliente, correo_cliente)
SELECT idcliente, nombre_cliente, correo_cliente
FROM cli_desnorm;

INSERT INTO producto_3fn (idproducto, nombre_producto, color_producto)
SELECT idproducto, nombre_producto, color_producto
FROM prod_desnorm;

INSERT INTO venta_3fn (idventa, fecha, idcliente)
SELECT idventa, fecha, idcliente
FROM vta_desnorm;

INSERT INTO detalle_venta_3fn (id_renglon, idventa, idproducto, cantidad, precio_unitario)
SELECT id_renglon, idventa, idproducto, cantidad, precio_unitario
FROM renglon_vta_desnorm;