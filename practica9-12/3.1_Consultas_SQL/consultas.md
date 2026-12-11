# Ejercicio 3.1 — Consultas sobre el proyecto propio

**Boutique Style · Bases de Datos · Prácticas 9, 10, 11 y 12**

**Integrantes:** 
Irvin Martinez Gonzalez
Alonso Peña Valeria Elide
Pereza Mateos Evelyn Yamilet

**Entorno de comprobación:** PostgreSQL / pgAdmin 4, base `boutique_2_2`, esquema `public`, servidor registrado como `practica3`.
Las cuatro tablas normalizadas contienen 12 registros cada una. Las 27 consultas se ejecutaron en la base local el 10 de diciembre de 2026; las tablas siguientes transcriben los resultados de las capturas. Los scripts no modifican los datos. La cantidad de filas se toma de cada resultado. Los valores corresponden a esta carga de datos de 12 registros por tabla, no a la carga de tres detalles que figuraba en la migración del repositorio revisada previamente. Para reproducir exactamente estos resultados en el contenedor, se deberá utilizar la carga de datos local correspondiente.
Se utilizó IA generativa como apoyo para redactar y organizar las consultas y la documentación; las evidencias proceden de ejecuciones en pgAdmin.
## Verificación inicial

| Tabla | Registros |
| --- | ---: |
| cliente_3fn | 12 |
| producto_3fn | 12 |
| venta_3fn | 12 |
| detalle_venta_3fn | 12 |

[Captura de verificación inicial](evidencias/3.1/00-verificacion.png)

## Proyección, duplicados y orden

### Consulta 01

**Pregunta:** ¿Qué colores de productos ofrece Boutique Style sin repetirlos?

**Archivo:** [01-proyeccion-colores.sql](consultas/01-proyeccion-colores.sql)

```sql
-- Consulta 01: ¿Qué colores de productos ofrece Boutique Style sin repetirlos?
SELECT DISTINCT color_producto
FROM producto_3fn
ORDER BY color_producto ASC;
```

**Resultado real:** 8 fila(s).

| color_producto |
| --- |
| Azul |
| Beige |
| Blanco |
| Café |
| Crema |
| Gris |
| Negro |
| Rojo |

**Comprobación:** Al revisar los 12 productos de la consulta 02 aparecen exactamente ocho colores distintos; azul y blanco se repiten dos veces y negro tres.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/01-proyeccion-colores.png).

### Consulta 02

**Pregunta:** ¿Cuáles son los productos del catálogo ordenados primero por color y después por nombre?

**Archivo:** [02-proyeccion-catalogo.sql](consultas/02-proyeccion-catalogo.sql)

```sql
-- Consulta 02: ¿Cuáles son los productos del catálogo ordenados primero por color y después por nombre?
SELECT nombre_producto, color_producto
FROM producto_3fn
ORDER BY color_producto ASC,
         nombre_producto ASC;
```

**Resultado real:** 12 fila(s).

| nombre_producto | color_producto |
| --- | --- |
| Cargo Denim | Azul |
| Short Mezclilla | Azul |
| Pantalón Palazzo | Beige |
| Blusa Básica | Blanco |
| Top Tirantes | Blanco |
| Falda Midi | Café |
| Blazer Ligero | Crema |
| Cardigan Punto | Gris |
| Blusa Satinada | Negro |
| Chamarra Cropped | Negro |
| Sudadera Hoodie | Negro |
| Vestido Corto | Rojo |

**Comprobación:** Se conservan los 12 productos del conteo inicial; dentro de cada color los nombres están en orden ascendente.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/02-proyeccion-catalogo.png).

## Condiciones

### Consulta 03

**Pregunta:** ¿Qué productos del catálogo son blusas?

**Archivo:** [03-condicion-like.sql](consultas/03-condicion-like.sql)

```sql
-- Consulta 03: ¿Qué productos del catálogo son blusas?
SELECT idproducto, nombre_producto, color_producto
FROM producto_3fn
WHERE nombre_producto LIKE 'Blusa%'
ORDER BY nombre_producto;
```

**Resultado real:** 2 fila(s).

| idproducto | nombre_producto | color_producto |
| --- | --- | --- |
| 11 | Blusa Básica | Blanco |
| 10 | Blusa Satinada | Negro |

**Comprobación:** En el catálogo de la consulta 02 solo dos nombres comienzan por Blusa.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/03-condicion-like.png).

### Consulta 04

**Pregunta:** ¿Qué detalles de venta tienen un precio unitario entre $300 y $800?

**Archivo:** [04-condicion-between.sql](consultas/04-condicion-between.sql)

```sql
-- Consulta 04: ¿Qué detalles de venta tienen un precio unitario entre $300 y $800?
SELECT idventa, idproducto, cantidad, precio_unitario
FROM detalle_venta_3fn
WHERE precio_unitario BETWEEN 300 AND 800
ORDER BY precio_unitario;
```

**Resultado real:** 10 fila(s).

| idventa | idproducto | cantidad | precio_unitario |
| --- | --- | --- | --- |
| 106 | 15 | 2 | 410.00 |
| 102 | 11 | 2 | 450.00 |
| 101 | 10 | 1 | 450.00 |
| 108 | 17 | 1 | 490.00 |
| 105 | 14 | 1 | 540.00 |
| 109 | 18 | 2 | 560.00 |
| 111 | 20 | 1 | 580.00 |
| 104 | 13 | 1 | 650.00 |
| 110 | 19 | 1 | 710.00 |
| 103 | 12 | 1 | 780.00 |

**Comprobación:** Del reporte 14 se excluyen únicamente los precios 960 y 890; los diez restantes están dentro del intervalo inclusivo.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/04-condicion-between.png).

### Consulta 05

**Pregunta:** ¿Qué productos son negros, blancos o azules y tienen un nombre registrado?

**Archivo:** [05-condicion-in-null.sql](consultas/05-condicion-in-null.sql)

```sql
-- Consulta 05: ¿Qué productos son negros, blancos o azules y tienen un nombre registrado?
SELECT idproducto, nombre_producto, color_producto
FROM producto_3fn
WHERE color_producto IN ('Negro', 'Blanco', 'Azul')
AND nombre_producto IS NOT NULL
ORDER BY color_producto, nombre_producto;
```

**Resultado real:** 7 fila(s).

| idproducto | nombre_producto | color_producto |
| --- | --- | --- |
| 12 | Cargo Denim | Azul |
| 20 | Short Mezclilla | Azul |
| 11 | Blusa Básica | Blanco |
| 15 | Top Tirantes | Blanco |
| 10 | Blusa Satinada | Negro |
| 19 | Chamarra Cropped | Negro |
| 13 | Sudadera Hoodie | Negro |

**Comprobación:** El catálogo 02 contiene dos azules, dos blancos y tres negros, todos con nombre. IS NOT NULL es la prueba correcta de ausencia de nulos.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/05-condicion-in-null.png).

## Funciones agregadas

### Consulta 06

**Pregunta:** ¿Cuántos detalles de venta tenemos, cuántas prendas se vendieron y cuánto dinero se obtuvo?

**Archivo:** [06-agregadas-ventas.sql](consultas/06-agregadas-ventas.sql)

```sql
-- Consulta 06: ¿Cuántos detalles de venta tenemos, cuántas prendas se vendieron y cuánto dinero se obtuvo?
SELECT COUNT(*) AS total_registros,
       COUNT(precio_unitario) AS precios_registrados,
       SUM(cantidad) AS unidades_vendidas,
       SUM(cantidad * precio_unitario) AS ingresos_totales
FROM detalle_venta_3fn;
```

**Resultado real:** 1 fila(s).

| total_registros | precios_registrados | unidades_vendidas | ingresos_totales |
| --- | --- | --- | --- |
| 12 | 12 | 15 | 8890.00 |

**Comprobación:** El reporte 14 permite sumar las cantidades (15) y los importes (8890); COUNT(*) y COUNT(precio_unitario) coinciden en 12, por lo que no hay precios nulos. COUNT(*) incluye filas con nulos; COUNT(columna) y SUM ignoran los nulos de su argumento.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/06-agregadas-ventas.png).

### Consulta 07

**Pregunta:** ¿Cuál es el precio promedio, mínimo y máximo de los productos vendidos, y cuál es el promedio de precio en los detalles con más de una unidad?

**Archivo:** [07-agregadas-precios.sql](consultas/07-agregadas-precios.sql)

```sql
-- Consulta 07: ¿Cuál es el precio promedio, mínimo y máximo de los productos vendidos, y cuál es el promedio de precio en los detalles con más de una unidad?
SELECT ROUND(AVG(precio_unitario), 2) AS precio_promedio,
       MIN(precio_unitario) AS precio_minimo,
       MAX(precio_unitario) AS precio_maximo,
       ROUND(AVG(CASE WHEN cantidad > 1
           THEN precio_unitario END), 2) AS promedio_compra_multiple
FROM detalle_venta_3fn;
```

**Resultado real:** 1 fila(s).

| precio_promedio | precio_minimo | precio_maximo | promedio_compra_multiple |
| --- | --- | --- | --- |
| 622.50 | 410.00 | 960.00 | 473.33 |

**Comprobación:** Los 12 precios suman 7470 y su promedio es 622.50; el mínimo es 410 y máximo 960. CASE produce nueve NULL y tres precios (450, 410, 560); AVG ignora los NULL: 1420/3 = 473.33. SUM, MIN y MAX también ignoran NULL.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/07-agregadas-precios.png).

## Agrupación

### Consulta 08

**Pregunta:** ¿Qué colores tienen dos o más productos diferentes en el catálogo?

**Archivo:** [08-agrupacion-colores.sql](consultas/08-agrupacion-colores.sql)

```sql
-- Consulta 08: ¿Qué colores tienen dos o más productos diferentes en el catálogo?
SELECT color_producto,
       COUNT(*) AS total_productos
FROM producto_3fn
GROUP BY color_producto
HAVING COUNT(*) >= 2
ORDER BY total_productos DESC, color_producto;
```

**Resultado real:** 3 fila(s).

| color_producto | total_productos |
| --- | --- |
| Negro | 3 |
| Azul | 2 |
| Blanco | 2 |

**Comprobación:** Al contar por color en 02, solo estos tres grupos tienen al menos dos productos; HAVING elimina los demás.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/08-agrupacion-colores.png).

### Consulta 09

**Pregunta:** ¿Qué productos han vendido dos o más unidades?

**Archivo:** [09-agrupacion-unidades.sql](consultas/09-agrupacion-unidades.sql)

```sql
-- Consulta 09: ¿Qué productos han vendido dos o más unidades?
SELECT p.idproducto,
       p.nombre_producto,
       SUM(d.cantidad) AS unidades_vendidas
FROM producto_3fn p
INNER JOIN detalle_venta_3fn d
ON p.idproducto = d.idproducto
GROUP BY p.idproducto, p.nombre_producto
HAVING SUM(d.cantidad) >= 2
ORDER BY unidades_vendidas DESC, p.idproducto;
```

**Resultado real:** 3 fila(s).

| idproducto | nombre_producto | unidades_vendidas |
| --- | --- | --- |
| 11 | Blusa Básica | 2 |
| 15 | Top Tirantes | 2 |
| 18 | Vestido Corto | 2 |

**Comprobación:** Los detalles del reporte 14 muestran exactamente estos tres productos con dos unidades; los demás tienen una.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/09-agrupacion-unidades.png).

### Consulta 10

**Pregunta:** ¿Qué colores generaron ingresos de al menos $1,000 considerando únicamente productos vendidos con precios unitarios de $500 o más?

**Archivo:** [10-agrupacion-ingresos.sql](consultas/10-agrupacion-ingresos.sql)

```sql
-- Consulta 10: ¿Qué colores generaron ingresos de al menos $1,000 considerando únicamente productos vendidos con precios unitarios de $500 o más?
SELECT p.color_producto,
       SUM(d.cantidad * d.precio_unitario) AS ingresos
FROM producto_3fn p
INNER JOIN detalle_venta_3fn d
ON p.idproducto = d.idproducto
WHERE d.precio_unitario >= 500
GROUP BY p.color_producto
HAVING SUM(d.cantidad * d.precio_unitario) >= 1000
ORDER BY ingresos DESC, p.color_producto;
```

**Resultado real:** 3 fila(s).

| color_producto | ingresos |
| --- | --- |
| Azul | 1360.00 |
| Negro | 1360.00 |
| Rojo | 1120.00 |

**Comprobación:** Con 14 y 02: azul 780+580, negro 650+710, rojo 2×560. WHERE filtra detalles antes de agrupar; HAVING filtra los totales de los grupos.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/10-agrupacion-ingresos.png).

## Reuniones

### Consulta 11

**Pregunta:** ¿Qué productos aparecen en detalles de venta de dos o más unidades?

**Archivo:** [11-reunion-interna.sql](consultas/11-reunion-interna.sql)

```sql
-- Consulta 11: ¿Qué productos aparecen en detalles de venta de dos o más unidades?
SELECT p.idproducto,
       p.nombre_producto,
       d.idventa,
       d.cantidad
FROM producto_3fn p
INNER JOIN detalle_venta_3fn d
ON p.idproducto = d.idproducto
AND d.cantidad >= 2
ORDER BY p.idproducto;
```

**Resultado real:** 3 fila(s).

| idproducto | nombre_producto | idventa | cantidad |
| --- | --- | --- | --- |
| 11 | Blusa Básica | 102 | 2 |
| 15 | Top Tirantes | 106 | 2 |
| 18 | Vestido Corto | 109 | 2 |

**Comprobación:** Coincide con los tres detalles de cantidad 2 del reporte 14; excluye los nueve productos restantes por no cumplir la condición de reunión.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/11-reunion-interna.png).

### Consulta 12

**Pregunta:** ¿Cuáles son todos los productos del catálogo, incluyendo aquellos que no aparecen en detalles de venta de dos o más unidades?

**Archivo:** [12-reunion-externa.sql](consultas/12-reunion-externa.sql)

```sql
-- Consulta 12: ¿Cuáles son todos los productos del catálogo, incluyendo aquellos que no aparecen en detalles de venta de dos o más unidades?
SELECT p.idproducto,
       p.nombre_producto,
       d.idventa,
       d.cantidad
FROM producto_3fn p
LEFT JOIN detalle_venta_3fn d
ON p.idproducto = d.idproducto
AND d.cantidad >= 2
ORDER BY p.idproducto;
```

**Resultado real:** 12 fila(s).

| idproducto | nombre_producto | idventa | cantidad |
| --- | --- | --- | --- |
| 10 | Blusa Satinada | NULL | NULL |
| 11 | Blusa Básica | 102 | 2 |
| 12 | Cargo Denim | NULL | NULL |
| 13 | Sudadera Hoodie | NULL | NULL |
| 14 | Falda Midi | NULL | NULL |
| 15 | Top Tirantes | 106 | 2 |
| 16 | Pantalón Palazzo | NULL | NULL |
| 17 | Cardigan Punto | NULL | NULL |
| 18 | Vestido Corto | 109 | 2 |
| 19 | Chamarra Cropped | NULL | NULL |
| 20 | Short Mezclilla | NULL | NULL |
| 21 | Blazer Ligero | NULL | NULL |

**Comprobación:** Se conservan los 12 productos; los IDs 10, 12, 13, 14, 16, 17, 19, 20 y 21 muestran NULL en las columnas de detalle y se perderían con INNER JOIN (consulta 11). No significa que nunca se vendieron, sino que no tienen un detalle que cumpla cantidad >= 2.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/12-reunion-externa.png).

### Consulta 13

**Pregunta:** ¿Qué pares de productos diferentes tienen el mismo color?

**Archivo:** [13-reunion-self.sql](consultas/13-reunion-self.sql)

```sql
-- Consulta 13: ¿Qué pares de productos diferentes tienen el mismo color?
SELECT p1.nombre_producto AS producto_1,
       p2.nombre_producto AS producto_2,
       p1.color_producto AS color
FROM producto_3fn p1
INNER JOIN producto_3fn p2
ON p1.color_producto = p2.color_producto
AND p1.idproducto < p2.idproducto
ORDER BY color, producto_1, producto_2;
```

**Resultado real:** 5 fila(s).

| producto_1 | producto_2 | color |
| --- | --- | --- |
| Cargo Denim | Short Mezclilla | Azul |
| Blusa Básica | Top Tirantes | Blanco |
| Blusa Satinada | Chamarra Cropped | Negro |
| Blusa Satinada | Sudadera Hoodie | Negro |
| Sudadera Hoodie | Chamarra Cropped | Negro |

**Comprobación:** En 08 hay dos azules (1 par), dos blancos (1 par) y tres negros (3 pares). El criterio de IDs evita pares invertidos y consigo mismo.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/13-reunion-self.png).

### Consulta 14

**Pregunta:** ¿Qué productos compró cada cliente, cuántas unidades adquirió y cuánto pagó por cada detalle de venta?

**Archivo:** [14-reunion-cuatro-tablas.sql](consultas/14-reunion-cuatro-tablas.sql)

```sql
-- Consulta 14: ¿Qué productos compró cada cliente, cuántas unidades adquirió y cuánto pagó por cada detalle de venta?
SELECT v.idventa,
       c.nombre_cliente,
       p.nombre_producto,
       d.cantidad,
       d.precio_unitario,
       d.cantidad * d.precio_unitario AS importe
FROM cliente_3fn c
INNER JOIN venta_3fn v
ON c.idcliente = v.idcliente
INNER JOIN detalle_venta_3fn d
ON v.idventa = d.idventa
INNER JOIN producto_3fn p
ON d.idproducto = p.idproducto
ORDER BY v.idventa, p.idproducto;
```

**Resultado real:** 12 fila(s).

| idventa | nombre_cliente | nombre_producto | cantidad | precio_unitario | importe |
| --- | --- | --- | --- | --- | --- |
| 101 | Valeria Alonso | Blusa Satinada | 1 | 450.00 | 450.00 |
| 102 | Sofía Mendoza | Blusa Básica | 2 | 450.00 | 900.00 |
| 103 | Camila Herrera | Cargo Denim | 1 | 780.00 | 780.00 |
| 104 | Renata Ortiz | Sudadera Hoodie | 1 | 650.00 | 650.00 |
| 105 | Fernanda Silva | Falda Midi | 1 | 540.00 | 540.00 |
| 106 | Mariana Castro | Top Tirantes | 2 | 410.00 | 820.00 |
| 107 | Daniela Rojas | Pantalón Palazzo | 1 | 960.00 | 960.00 |
| 108 | Paulina Vargas | Cardigan Punto | 1 | 490.00 | 490.00 |
| 109 | Andrea Navarro | Vestido Corto | 2 | 560.00 | 1120.00 |
| 110 | Lucía Delgado | Chamarra Cropped | 1 | 710.00 | 710.00 |
| 111 | Jimena Cruz | Short Mezclilla | 1 | 580.00 | 580.00 |
| 112 | Natalia Ramos | Blazer Ligero | 1 | 890.00 | 890.00 |

**Comprobación:** Los 12 detalles tienen coincidencias en las cuatro tablas. Sus 15 unidades y 8890 de importe total coinciden con 06. Se omitió fecha porque la columna v.fecha no existe en la base local.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/14-reunion-cuatro-tablas.png).

## Operaciones de conjuntos

### Consulta 15

**Pregunta:** ¿Qué productos del catálogo son negros, blancos o azules, sin duplicar registros?

**Archivo:** [15-conjuntos-union.sql](consultas/15-conjuntos-union.sql)

```sql
-- Consulta 15: ¿Qué productos del catálogo son negros, blancos o azules, sin duplicar registros?
SELECT idproducto, nombre_producto, color_producto
FROM producto_3fn
WHERE color_producto = 'Negro'

UNION

SELECT idproducto, nombre_producto, color_producto
FROM producto_3fn
WHERE color_producto IN ('Blanco', 'Azul')

ORDER BY color_producto, nombre_producto;
```

**Resultado real:** 7 fila(s).

| idproducto | nombre_producto | color_producto |
| --- | --- | --- |
| 12 | Cargo Denim | Azul |
| 20 | Short Mezclilla | Azul |
| 11 | Blusa Básica | Blanco |
| 15 | Top Tirantes | Blanco |
| 10 | Blusa Satinada | Negro |
| 19 | Chamarra Cropped | Negro |
| 13 | Sudadera Hoodie | Negro |

**Comprobación:** El conjunto de tres negros unido a cuatro blancos o azules coincide exactamente con las siete filas de 05.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/15-conjuntos-union.png).

### Consulta 16

**Pregunta:** ¿Qué productos se vendieron con un precio unitario menor o igual a $600 y no aparecen en detalles de venta de dos o más unidades?

**Archivo:** [16-conjuntos-intersect-except.sql](consultas/16-conjuntos-intersect-except.sql)

```sql
-- Consulta 16: ¿Qué productos se vendieron con un precio unitario menor o igual a $600 y no aparecen en detalles de venta de dos o más unidades?
(
    SELECT idproducto, nombre_producto
    FROM producto_3fn

    INTERSECT

    SELECT p.idproducto, p.nombre_producto
    FROM producto_3fn p
    INNER JOIN detalle_venta_3fn d
    ON p.idproducto = d.idproducto
    WHERE d.precio_unitario <= 600
)

EXCEPT

SELECT p.idproducto, p.nombre_producto
FROM producto_3fn p
INNER JOIN detalle_venta_3fn d
ON p.idproducto = d.idproducto
WHERE d.cantidad >= 2

ORDER BY idproducto;
```

**Resultado real:** 4 fila(s).

| idproducto | nombre_producto |
| --- | --- |
| 10 | Blusa Satinada |
| 14 | Falda Midi |
| 17 | Cardigan Punto |
| 20 | Short Mezclilla |

**Comprobación:** Del reporte 14 hay siete productos con precio <=600; se eliminan los tres de 11 (cantidad >=2), quedando cuatro.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/16-conjuntos-intersect-except.png).

## Subconsultas en WHERE

### Consulta 17

**Pregunta:** ¿Qué clientes han comprado productos de color negro?

**Archivo:** [17-where-in.sql](consultas/17-where-in.sql)

```sql
-- Consulta 17: ¿Qué clientes han comprado productos de color negro?
SELECT idcliente, nombre_cliente
FROM cliente_3fn
WHERE idcliente IN (
    SELECT v.idcliente
    FROM venta_3fn v
    INNER JOIN detalle_venta_3fn d
    ON v.idventa = d.idventa
    INNER JOIN producto_3fn p
    ON d.idproducto = p.idproducto
    WHERE p.color_producto = 'Negro'
)
ORDER BY idcliente;
```

**Resultado real:** 3 fila(s).

| idcliente | nombre_cliente |
| --- | --- |
| 1 | Valeria Alonso |
| 4 | Renata Ortiz |
| 10 | Lucía Delgado |

**Comprobación:** Al cruzar los productos negros de 05 con el reporte 14 aparecen los clientes 1, 4 y 10.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/17-where-in.png).

### Consulta 18

**Pregunta:** ¿Qué productos se vendieron con un precio unitario superior al promedio general?

**Archivo:** [18-where-escalar.sql](consultas/18-where-escalar.sql)

```sql
-- Consulta 18: ¿Qué productos se vendieron con un precio unitario superior al promedio general?
SELECT p.idproducto,
       p.nombre_producto,
       d.precio_unitario
FROM producto_3fn p
INNER JOIN detalle_venta_3fn d
ON p.idproducto = d.idproducto
WHERE d.precio_unitario > (
    SELECT AVG(precio_unitario)
    FROM detalle_venta_3fn
)
ORDER BY d.precio_unitario DESC;
```

**Resultado real:** 5 fila(s).

| idproducto | nombre_producto | precio_unitario |
| --- | --- | --- |
| 16 | Pantalón Palazzo | 960.00 |
| 21 | Blazer Ligero | 890.00 |
| 12 | Cargo Denim | 780.00 |
| 19 | Chamarra Cropped | 710.00 |
| 13 | Sudadera Hoodie | 650.00 |

**Comprobación:** Se usa el promedio escalar de 07 (622.50); exactamente cinco precios de 14 son mayores.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/18-where-escalar.png).

### Consulta 19

**Pregunta:** ¿Qué productos se vendieron a un precio superior al de todos los productos negros vendidos?

**Archivo:** [19-where-all.sql](consultas/19-where-all.sql)

```sql
-- Consulta 19: ¿Qué productos se vendieron a un precio superior al de todos los productos negros vendidos?
SELECT p.idproducto,
       p.nombre_producto,
       d.precio_unitario
FROM producto_3fn p
INNER JOIN detalle_venta_3fn d
ON p.idproducto = d.idproducto
WHERE d.precio_unitario > ALL (
    SELECT d2.precio_unitario
    FROM detalle_venta_3fn d2
    INNER JOIN producto_3fn p2
    ON d2.idproducto = p2.idproducto
    WHERE p2.color_producto = 'Negro'
    AND d2.precio_unitario IS NOT NULL
)
ORDER BY d.precio_unitario DESC;
```

**Resultado real:** 3 fila(s).

| idproducto | nombre_producto | precio_unitario |
| --- | --- | --- |
| 16 | Pantalón Palazzo | 960.00 |
| 21 | Blazer Ligero | 890.00 |
| 12 | Cargo Denim | 780.00 |

**Comprobación:** Los precios de los productos negros son 450, 650 y 710 (02 y 14). Solo 780, 890 y 960 superan los tres. ALL sería verdadero para un conjunto vacío, pero aquí existen tres valores.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/19-where-all.png).

## Subconsultas en FROM

### Consulta 20

**Pregunta:** ¿Cuál es el importe promedio, mínimo y máximo de las ventas completas de Boutique Style?

**Archivo:** [20-from-estadisticas.sql](consultas/20-from-estadisticas.sql)

```sql
-- Consulta 20: ¿Cuál es el importe promedio, mínimo y máximo de las ventas completas de Boutique Style?
SELECT COUNT(*) AS total_ventas,
       ROUND(AVG(total_venta), 2) AS promedio_venta,
       MIN(total_venta) AS venta_minima,
       MAX(total_venta) AS venta_maxima
FROM (
    SELECT idventa,
           SUM(cantidad * precio_unitario) AS total_venta
    FROM detalle_venta_3fn
    GROUP BY idventa
) AS resumen_ventas;
```

**Resultado real:** 1 fila(s).

| total_ventas | promedio_venta | venta_minima | venta_maxima |
| --- | --- | --- | --- |
| 12 | 740.83 | 450.00 | 1120.00 |

**Comprobación:** El reporte 14 confirma 12 ventas con detalle, 8890/12 = 740.83, mínimo 450 y máximo 1120. La tabla derivada calcula primero el total por venta, sin confundirlo con el promedio por detalle si una venta tiene varios renglones.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/20-from-estadisticas.png).

### Consulta 21

**Pregunta:** ¿Cuánto ingreso genera en promedio cada producto vendido, según su color?

**Archivo:** [21-from-ingreso-color.sql](consultas/21-from-ingreso-color.sql)

```sql
-- Consulta 21: ¿Cuánto ingreso genera en promedio cada producto vendido, según su color?
SELECT color_producto,
       COUNT(*) AS productos_vendidos,
       SUM(ingreso_producto) AS ingreso_total,
       ROUND(AVG(ingreso_producto), 2) AS ingreso_promedio
FROM (
    SELECT p.idproducto,
           p.color_producto,
           SUM(d.cantidad * d.precio_unitario)
           AS ingreso_producto
    FROM producto_3fn p
    INNER JOIN detalle_venta_3fn d
    ON p.idproducto = d.idproducto
    GROUP BY p.idproducto, p.color_producto
) AS resumen_productos
GROUP BY color_producto
ORDER BY ingreso_promedio DESC, color_producto;
```

**Resultado real:** 8 fila(s).

| color_producto | productos_vendidos | ingreso_total | ingreso_promedio |
| --- | --- | --- | --- |
| Rojo | 1 | 1120.00 | 1120.00 |
| Beige | 1 | 960.00 | 960.00 |
| Crema | 1 | 890.00 | 890.00 |
| Blanco | 2 | 1720.00 | 860.00 |
| Azul | 2 | 1360.00 | 680.00 |
| Negro | 3 | 1810.00 | 603.33 |
| Café | 1 | 540.00 | 540.00 |
| Gris | 1 | 490.00 | 490.00 |

**Comprobación:** La suma de los ingresos por color es 8890 (06); por ejemplo blanco (900+820)/2=860. La tabla derivada calcula primero los ingresos por producto y luego el promedio por color, incluso con varios detalles por producto.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/21-from-ingreso-color.png).

## Subconsultas correlacionadas

### Consulta 22

**Pregunta:** ¿Qué clientes realizaron alguna compra de dos o más unidades del mismo producto?

**Archivo:** [22-correlacion-exists.sql](consultas/22-correlacion-exists.sql)

```sql
-- Consulta 22: ¿Qué clientes realizaron alguna compra de dos o más unidades del mismo producto?
SELECT c.idcliente, c.nombre_cliente
FROM cliente_3fn c
WHERE EXISTS (
    SELECT 1
    FROM venta_3fn v
    INNER JOIN detalle_venta_3fn d
    ON v.idventa = d.idventa
    WHERE v.idcliente = c.idcliente
    AND d.cantidad >= 2
)
ORDER BY c.idcliente;
```

**Resultado real:** 3 fila(s).

| idcliente | nombre_cliente |
| --- | --- |
| 2 | Sofía Mendoza |
| 6 | Mariana Castro |
| 9 | Andrea Navarro |

**Comprobación:** Las ventas 102, 106 y 109 de 11 y 14 corresponden a esos tres clientes; la correlación se realiza con c.idcliente.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/22-correlacion-exists.png).

### Consulta 23

**Pregunta:** ¿Qué productos no tienen ninguna venta con precio unitario superior a $600?

**Archivo:** [23-correlacion-not-exists.sql](consultas/23-correlacion-not-exists.sql)

```sql
-- Consulta 23: ¿Qué productos no tienen ninguna venta con precio unitario superior a $600?
SELECT p.idproducto, p.nombre_producto
FROM producto_3fn p
WHERE NOT EXISTS (
    SELECT 1
    FROM detalle_venta_3fn d
    WHERE d.idproducto = p.idproducto
    AND d.precio_unitario > 600
)
ORDER BY p.idproducto;
```

**Resultado real:** 7 fila(s).

| idproducto | nombre_producto |
| --- | --- |
| 10 | Blusa Satinada |
| 11 | Blusa Básica |
| 14 | Falda Midi |
| 15 | Top Tirantes |
| 17 | Cardigan Punto |
| 18 | Vestido Corto |
| 20 | Short Mezclilla |

**Comprobación:** En 14 hay cinco productos con precio >600; los otros siete cumplen. La consulta también conservaría productos sin ventas, porque no existe un detalle que incumpla.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/23-correlacion-not-exists.png).

### Consulta 24

**Pregunta:** ¿Qué clientes han realizado compras en las que todos los productos adquiridos tienen un precio unitario menor o igual a $800?

**Archivo:** [24-correlacion-todos.sql](consultas/24-correlacion-todos.sql)

```sql
-- Consulta 24: ¿Qué clientes han realizado compras en las que todos los productos adquiridos tienen un precio unitario menor o igual a $800?
SELECT c.idcliente, c.nombre_cliente
FROM cliente_3fn c
WHERE EXISTS (
    SELECT 1
    FROM venta_3fn v
    INNER JOIN detalle_venta_3fn d
    ON v.idventa = d.idventa
    WHERE v.idcliente = c.idcliente
)
AND NOT EXISTS (
    SELECT 1
    FROM venta_3fn v
    INNER JOIN detalle_venta_3fn d
    ON v.idventa = d.idventa
    WHERE v.idcliente = c.idcliente
    AND (
        d.precio_unitario > 800
        OR d.precio_unitario IS NULL
    )
)
ORDER BY c.idcliente;
```

**Resultado real:** 10 fila(s).

| idcliente | nombre_cliente |
| --- | --- |
| 1 | Valeria Alonso |
| 2 | Sofía Mendoza |
| 3 | Camila Herrera |
| 4 | Renata Ortiz |
| 5 | Fernanda Silva |
| 6 | Mariana Castro |
| 8 | Paulina Vargas |
| 9 | Andrea Navarro |
| 10 | Lucía Delgado |
| 11 | Jimena Cruz |

**Comprobación:** En 14, Daniela Rojas (960) y Natalia Ramos (890) incumplen; los demás diez tienen compras y ningún precio >800 o NULL. EXISTS excluye clientes sin compras.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/24-correlacion-todos.png).

## Consultas analíticas

### Consulta 25

**Pregunta:** ¿Qué clientes han realizado compras cuyo gasto total supera los $800?

**Archivo:** [25-analitica-with.sql](consultas/25-analitica-with.sql)

```sql
-- Consulta 25: ¿Qué clientes han realizado compras cuyo gasto total supera los $800?
WITH gastos_clientes AS (
    SELECT c.idcliente,
           c.nombre_cliente,
           SUM(d.cantidad * d.precio_unitario) AS gasto_total
    FROM cliente_3fn c
    INNER JOIN venta_3fn v
    ON c.idcliente = v.idcliente
    INNER JOIN detalle_venta_3fn d
    ON v.idventa = d.idventa
    GROUP BY c.idcliente, c.nombre_cliente
)
SELECT idcliente, nombre_cliente, gasto_total
FROM gastos_clientes
WHERE gasto_total > 800
ORDER BY gasto_total DESC, idcliente;
```

**Resultado real:** 5 fila(s).

| idcliente | nombre_cliente | gasto_total |
| --- | --- | --- |
| 9 | Andrea Navarro | 1120.00 |
| 7 | Daniela Rojas | 960.00 |
| 2 | Sofía Mendoza | 900.00 |
| 12 | Natalia Ramos | 890.00 |
| 6 | Mariana Castro | 820.00 |

**Comprobación:** Se contrastaron los importes del reporte 14: 1120, 960, 900, 890 y 820 son los únicos superiores a 800; la CTE agrupa por cliente.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/25-analitica-with.png).

### Consulta 26

**Pregunta:** ¿Qué posición ocupa cada producto según la cantidad de unidades vendidas?

**Archivo:** [26-analitica-dense-rank.sql](consultas/26-analitica-dense-rank.sql)

```sql
-- Consulta 26: ¿Qué posición ocupa cada producto según la cantidad de unidades vendidas?
SELECT p.idproducto,
       p.nombre_producto,
       SUM(d.cantidad) AS unidades_vendidas,
       DENSE_RANK() OVER (
           ORDER BY SUM(d.cantidad) DESC
       ) AS posicion
FROM producto_3fn p
INNER JOIN detalle_venta_3fn d
ON p.idproducto = d.idproducto
GROUP BY p.idproducto, p.nombre_producto
ORDER BY posicion, p.idproducto;
```

**Resultado real:** 12 fila(s).

| idproducto | nombre_producto | unidades_vendidas | posicion |
| --- | --- | --- | --- |
| 11 | Blusa Básica | 2 | 1 |
| 15 | Top Tirantes | 2 | 1 |
| 18 | Vestido Corto | 2 | 1 |
| 10 | Blusa Satinada | 1 | 2 |
| 12 | Cargo Denim | 1 | 2 |
| 13 | Sudadera Hoodie | 1 | 2 |
| 14 | Falda Midi | 1 | 2 |
| 16 | Pantalón Palazzo | 1 | 2 |
| 17 | Cardigan Punto | 1 | 2 |
| 19 | Chamarra Cropped | 1 | 2 |
| 20 | Short Mezclilla | 1 | 2 |
| 21 | Blazer Ligero | 1 | 2 |

**Comprobación:** Coincide con 09: tres productos tienen dos unidades y reciben posición 1; los nueve restantes tienen una y posición 2. Total 15 unidades (06).

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/26-analitica-dense-rank.png).

### Consulta 27

**Pregunta:** ¿Cómo se acumulan los ingresos de Boutique Style conforme al identificador de cada venta?

**Archivo:** [27-analitica-acumulado.sql](consultas/27-analitica-acumulado.sql)

```sql
-- Consulta 27: ¿Cómo se acumulan los ingresos de Boutique Style conforme al identificador de cada venta?
SELECT idventa,
       SUM(cantidad * precio_unitario) AS importe_venta,
       SUM(SUM(cantidad * precio_unitario)) OVER (
           ORDER BY idventa
           ROWS BETWEEN UNBOUNDED PRECEDING
           AND CURRENT ROW
       ) AS ingreso_acumulado
FROM detalle_venta_3fn
GROUP BY idventa
ORDER BY idventa;
```

**Resultado real:** 12 fila(s).

| idventa | importe_venta | ingreso_acumulado |
| --- | --- | --- |
| 101 | 450.00 | 450.00 |
| 102 | 900.00 | 1350.00 |
| 103 | 780.00 | 2130.00 |
| 104 | 650.00 | 2780.00 |
| 105 | 540.00 | 3320.00 |
| 106 | 820.00 | 4140.00 |
| 107 | 960.00 | 5100.00 |
| 108 | 490.00 | 5590.00 |
| 109 | 1120.00 | 6710.00 |
| 110 | 710.00 | 7420.00 |
| 111 | 580.00 | 8000.00 |
| 112 | 890.00 | 8890.00 |

**Comprobación:** Se suman progresivamente los importes de 14 en orden de ID (no necesariamente orden cronológico): 450+900=1350, y el último acumulado 8890 coincide con 06.

**Evidencia:** [Captura de pgAdmin](evidencias/3.1/27-analitica-acumulado.png).

## Resumen
Se completaron las 27 consultas: 2 de proyección, 3 de condiciones, 2 agregadas, 3 de agrupación, 4 reuniones, 2 operaciones de conjuntos, 3 subconsultas en WHERE, 2 en FROM, 3 correlacionadas y 3 analíticas. El total de ingresos de 06, 14, 21 y 27 coincide: 8890.00. La integración del contenedor se realiza en la Parte 5.
