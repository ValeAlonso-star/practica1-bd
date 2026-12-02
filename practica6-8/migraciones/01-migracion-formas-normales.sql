-- Ejercicio 1.3 - Punto 4: Creación y migración a esquema normalizado (Boutique Style)

DROP TABLE IF EXISTS renglon_vta_desnorm;
DROP TABLE IF EXISTS vta_desnorm;
DROP TABLE IF EXISTS cli_desnorm;
DROP TABLE IF EXISTS prod_desnorm;
DROP TABLE IF EXISTS venta_producto_cliente_desnorm;

-- 1. Tabla desnormalizada poblada de ejemplo
CREATE TABLE venta_producto_cliente_desnorm (
    id_renglon      SERIAL PRIMARY KEY,
    idventa         INT NOT NULL,
    fecha           DATE NOT NULL,
    idcliente       INT NOT NULL,
    nombre_cliente  VARCHAR(100) NOT NULL,
    correo_cliente  VARCHAR(120) NOT NULL,
    idproducto      INT NOT NULL,
    nombre_producto VARCHAR(100) NOT NULL,
    color_producto  VARCHAR(40) NOT NULL,
    cantidad        INT NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMERIC(10, 2) NOT NULL CHECK (precio_unitario >= 0)
);

INSERT INTO venta_producto_cliente_desnorm (
    idventa, fecha, idcliente, nombre_cliente, correo_cliente,
    idproducto, nombre_producto, color_producto, cantidad, precio_unitario
) VALUES
    (101, '2026-11-10', 1, 'Valeria Alonso', 'valeria.alonso@ejemplo.com', 10, 'Blusa Satinada', 'Negro', 1, 450.00),
    (101, '2026-11-10', 1, 'Valeria Alonso', 'valeria.alonso@ejemplo.com', 12, 'Cargo Denim', 'Azul', 1, 780.00),
    (102, '2026-11-12', 2, 'Sofía Mendoza', 'sofia.mendoza@ejemplo.com', 10, 'Blusa Satinada', 'Negro', 2, 450.00);

-- 2. Migración dentro de transacción hacia tablas normalizadas (3FN / BCNF)
BEGIN;

CREATE TABLE prod_desnorm (
    idproducto      INT PRIMARY KEY,
    nombre_producto VARCHAR(100) NOT NULL,
    color_producto  VARCHAR(40) NOT NULL
);

CREATE TABLE cli_desnorm (
    idcliente       INT PRIMARY KEY,
    nombre_cliente  VARCHAR(100) NOT NULL,
    correo_cliente  VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE vta_desnorm (
    idventa   INT PRIMARY KEY,
    fecha     DATE NOT NULL,
    idcliente INT NOT NULL REFERENCES cli_desnorm(idcliente)
);

CREATE TABLE renglon_vta_desnorm (
    id_renglon      INT PRIMARY KEY,
    idventa         INT NOT NULL REFERENCES vta_desnorm(idventa),
    idproducto      INT NOT NULL REFERENCES prod_desnorm(idproducto),
    cantidad        INT NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMERIC(10, 2) NOT NULL CHECK (precio_unitario >= 0)
);

INSERT INTO prod_desnorm (idproducto, nombre_producto, color_producto)
SELECT DISTINCT idproducto, nombre_producto, color_producto
FROM venta_producto_cliente_desnorm
ORDER BY idproducto;

INSERT INTO cli_desnorm (idcliente, nombre_cliente, correo_cliente)
SELECT DISTINCT idcliente, nombre_cliente, correo_cliente
FROM venta_producto_cliente_desnorm
ORDER BY idcliente;

INSERT INTO vta_desnorm (idventa, fecha, idcliente)
SELECT DISTINCT idventa, fecha, idcliente
FROM venta_producto_cliente_desnorm
ORDER BY idventa;

INSERT INTO renglon_vta_desnorm (id_renglon, idventa, idproducto, cantidad, precio_unitario)
SELECT id_renglon, idventa, idproducto, cantidad, precio_unitario
FROM venta_producto_cliente_desnorm
ORDER BY id_renglon;

COMMIT;

-- 3. Verificación de conteo de filas
SELECT 'venta_producto_cliente_desnorm' AS tabla, COUNT(*) AS filas FROM venta_producto_cliente_desnorm
UNION ALL
SELECT 'prod_desnorm', COUNT(*) FROM prod_desnorm
UNION ALL
SELECT 'cli_desnorm', COUNT(*) FROM cli_desnorm
UNION ALL
SELECT 'vta_desnorm', COUNT(*) FROM vta_desnorm
UNION ALL
SELECT 'renglon_vta_desnorm', COUNT(*) FROM renglon_vta_desnorm;
