# Ejercicio 2.2. Álgebra relacional de Boutique Style

Integrantes: 
Irvin Martinez Gonzalez.
Alonso Peña Valeria Elide
Perez Mateos Evelyn Yamilet

Las consultas utilizan la muestra de [grupo.txt](relax/grupo.txt), con 12 clientes, 12 productos, 12 ventas y 12 detalles de venta. En pgAdmin se cargó la misma muestra en la base local boutique_2_2. Las comprobaciones comparan filas y valores. ORDER BY en SQL únicamente facilita su lectura.

Cada consulta incluye su pregunta, expresión, capturas de RelaX, SQL equivalente y resultado de PostgreSQL. La consulta 10 incluye las dos páginas de RelaX para documentar sus doce filas.

## 01. Selección σ

¿Qué renglones registraron dos o más unidades vendidas?

**Expresión para RelaX**

```text
σ cantidad >= 2 (detalle_venta_3fn)
```

La selección conserva todas las columnas y solo deja pasar las filas que cumplen cantidad ≥ 2.

![Árbol y resultado de la consulta 01 en RelaX](evidencias/01-relax.webp)

**SQL equivalente**

```sql
SELECT idventa, idproducto, cantidad, precio_unitario
FROM detalle_venta_3fn
WHERE cantidad >= 2
ORDER BY idventa;
```

![SQL y resultado de la consulta 01 en pgAdmin](evidencias/01-pgadmin.webp)

**Comprobación en PostgreSQL**. Ambos programas muestran las ventas 102, 106 y 109, con cantidad 2. La columna de precio queda fuera de la captura de RelaX. Los precios completos se ven en pgAdmin.

| idventa | idproducto | cantidad | precio_unitario |
| --- | --- | --- | --- |
| 102 | 11 | 2 | 450.00 |
| 106 | 15 | 2 | 410.00 |
| 109 | 18 | 2 | 560.00 |


![Expresión escrita en RelaX](evidencias/01-relax-consulta.webp)

[Archivo SQL ejecutable](consultas/01-seleccion.sql)

## 02. Proyección π

¿Qué colores distintos hay en el catálogo?

**Expresión para RelaX**

```text
π color_producto (producto_3fn)
```

La proyección deja una sola columna. DISTINCT evita repetir Negro, Azul y Blanco en SQL.

![Árbol y resultado de la consulta 02 en RelaX](evidencias/02-relax.webp)

**SQL equivalente**

```sql
SELECT DISTINCT color_producto
FROM producto_3fn
ORDER BY color_producto;
```

![SQL y resultado de la consulta 02 en pgAdmin](evidencias/02-pgadmin.webp)

**Comprobación en PostgreSQL**. Coinciden las 8 filas y sus valores.

| color_producto |
| --- |
| Café |
| Beige |
| Azul |
| Negro |
| Rojo |
| Gris |
| Blanco |
| Crema |

[Archivo SQL ejecutable](consultas/02-proyeccion.sql)

## 03. Selección y proyección

¿Cuáles son los nombres de los productos negros?

**Expresión para RelaX**

```text
π nombre_producto (σ color_producto = 'Negro' (producto_3fn))
```

Lee la expresión de adentro hacia afuera. Primero se eligen las prendas negras y después se conserva su nombre.

![Árbol y resultado de la consulta 03 en RelaX](evidencias/03-relax.webp)

**SQL equivalente**

```sql
SELECT DISTINCT nombre_producto
FROM producto_3fn
WHERE color_producto = 'Negro'
ORDER BY nombre_producto;
```

![SQL y resultado de la consulta 03 en pgAdmin](evidencias/03-pgadmin.webp)

**Comprobación en PostgreSQL**. Coinciden las 3 filas y sus valores.

| nombre_producto |
| --- |
| Blusa Satinada |
| Chamarra Cropped |
| Sudadera Hoodie |

[Archivo SQL ejecutable](consultas/03-seleccion-proyeccion.sql)

## 04. Unión ∪

¿Qué productos se vendieron a $550 o menos, en renglones de dos o más unidades, o cumplieron ambas condiciones?

**Expresión para RelaX**

```text
Economicos = π idproducto (σ precio_unitario <= 550 (detalle_venta_3fn))
Multiples = π idproducto (σ cantidad >= 2 (detalle_venta_3fn))
Economicos ∪ Multiples
```

Basta con aparecer en uno de los conjuntos. Cada identificador se reporta una sola vez.

![Árbol y resultado de la consulta 04 en RelaX](evidencias/04-relax.webp)

**SQL equivalente**

```sql
SELECT idproducto FROM detalle_venta_3fn WHERE precio_unitario <= 550
UNION
SELECT idproducto FROM detalle_venta_3fn WHERE cantidad >= 2
ORDER BY idproducto;
```

![SQL y resultado de la consulta 04 en pgAdmin](evidencias/04-pgadmin.webp)

**Comprobación en PostgreSQL**. Coinciden las 6 filas y sus valores.

| idproducto |
| --- |
| 10 |
| 18 |
| 11 |
| 15 |
| 14 |
| 17 |


La primera línea del SQL queda fuera de la captura de pgAdmin. El bloque de código anterior y el archivo SQL contienen la consulta completa.

[Archivo SQL ejecutable](consultas/04-union.sql)

## 05. Diferencia −

¿Qué productos se vendieron a $550 o menos y nunca aparecen en un renglón de dos o más unidades de la muestra?

**Expresión para RelaX**

```text
Economicos = π idproducto (σ precio_unitario <= 550 (detalle_venta_3fn))
Multiples = π idproducto (σ cantidad >= 2 (detalle_venta_3fn))
Economicos - Multiples
```

Se parte de los productos económicos y se eliminan los que también aparecen en pedidos de varias unidades.

![Árbol y resultado de la consulta 05 en RelaX](evidencias/05-relax.webp)

**SQL equivalente**

```sql
SELECT idproducto FROM detalle_venta_3fn WHERE precio_unitario <= 550
EXCEPT
SELECT idproducto FROM detalle_venta_3fn WHERE cantidad >= 2
ORDER BY idproducto;
```

![SQL y resultado de la consulta 05 en pgAdmin](evidencias/05-pgadmin.webp)

**Comprobación en PostgreSQL**. Coinciden las 3 filas y sus valores.

| idproducto |
| --- |
| 17 |
| 10 |
| 14 |


La primera línea del SQL queda fuera de la captura de pgAdmin. El bloque de código anterior y el archivo SQL contienen la consulta completa.

[Archivo SQL ejecutable](consultas/05-diferencia.sql)

## 06. Intersección ∩

¿Qué productos aparecen tanto entre los vendidos a $550 o menos como entre los vendidos en renglones de dos o más unidades?

**Expresión para RelaX**

```text
Economicos = π idproducto (σ precio_unitario <= 550 (detalle_venta_3fn))
Multiples = π idproducto (σ cantidad >= 2 (detalle_venta_3fn))
Economicos ∩ Multiples
```

El identificador debe pertenecer a ambos conjuntos. Las entradas son compatibles porque ambas proyectan solo idproducto con el mismo tipo.

![Árbol y resultado de la consulta 06 en RelaX](evidencias/06-relax.webp)

**SQL equivalente**

```sql
SELECT idproducto FROM detalle_venta_3fn WHERE precio_unitario <= 550
INTERSECT
SELECT idproducto FROM detalle_venta_3fn WHERE cantidad >= 2
ORDER BY idproducto;
```

![SQL y resultado de la consulta 06 en pgAdmin](evidencias/06-pgadmin.webp)

**Comprobación en PostgreSQL**. Coinciden las 2 filas y sus valores en ambos programas. Las diferencias de orden o de formato decimal no alteran los valores.

| idproducto |
| --- |
| 11 |
| 15 |


La primera línea del SQL queda fuera de la captura de pgAdmin. La consulta completa se conserva en el bloque SQL y en su archivo ejecutable.

[Archivo SQL ejecutable](consultas/06-interseccion.sql)

## 07. Producto cartesiano ×

¿Qué combinaciones posibles hay entre los clientes 1 y 2 y los productos azules?

**Expresión para RelaX**

```text
Clientes = π idcliente (σ idcliente <= 2 (cliente_3fn))
Azules = π idproducto (σ color_producto = 'Azul' (producto_3fn))
Clientes cross join Azules
```

Dos clientes por dos productos dan cuatro combinaciones. Son posibilidades. Para saber quién compró qué se necesitan venta y detalle_venta.

![Árbol y resultado de la consulta 07 en RelaX](evidencias/07-relax.webp)

**SQL equivalente**

```sql
SELECT c.idcliente, p.idproducto
FROM cliente_3fn AS c CROSS JOIN producto_3fn AS p
WHERE c.idcliente <= 2 AND p.color_producto = 'Azul'
ORDER BY c.idcliente, p.idproducto;
```

![SQL y resultado de la consulta 07 en pgAdmin](evidencias/07-pgadmin.webp)

**Comprobación en PostgreSQL**. Coinciden las 4 filas y sus valores en ambos programas. Las diferencias de orden o de formato decimal no alteran los valores.

| idcliente | idproducto |
| --- | --- |
| 1 | 12 |
| 1 | 20 |
| 2 | 12 |
| 2 | 20 |

[Archivo SQL ejecutable](consultas/07-cartesiano.sql)

## 08. Reunión natural ⋈

¿Qué venta, cliente y nombre corresponden a los renglones de dos o más unidades?

**Expresión para RelaX**

```text
Multiples = σ cantidad >= 2 (detalle_venta_3fn)
π idventa, idcliente, nombre_cliente ((Multiples ⋈ venta_3fn) ⋈ cliente_3fn)
```

Primero une detalle y venta por idventa. Luego une cada venta con cliente por idcliente. Solo aparecen clientes con una venta del subconjunto seleccionado.

![Árbol y resultado de la consulta 08 en RelaX](evidencias/08-relax.webp)

**SQL equivalente**

```sql
SELECT DISTINCT v.idventa, v.idcliente, c.nombre_cliente
FROM detalle_venta_3fn AS d
JOIN venta_3fn AS v USING (idventa)
JOIN cliente_3fn AS c USING (idcliente)
WHERE d.cantidad >= 2
ORDER BY v.idventa;
```

![SQL y resultado de la consulta 08 en pgAdmin](evidencias/08-pgadmin.webp)

**Comprobación en PostgreSQL**. Coinciden las 3 filas y sus valores en ambos programas. Las diferencias de orden o de formato decimal no alteran los valores.

| idventa | idcliente | nombre_cliente |
| --- | --- | --- |
| 102 | 2 | Sofía Mendoza |
| 109 | 9 | Andrea Navarro |
| 106 | 6 | Mariana Castro |

[Archivo SQL ejecutable](consultas/08-reunion-natural.sql)

## 09. Reunión theta ⋈ con desigualdad

¿Qué productos se vendieron a un precio unitario menor que el registrado para el producto 10?

**Expresión para RelaX**

```text
Referencia = π precio_unitario → precio_ref (σ idproducto = 10 (detalle_venta_3fn))
π idproducto, precio_unitario, precio_ref (detalle_venta_3fn ⋈ precio_unitario < precio_ref Referencia)
```

El producto 10 se vendió a $450. La condición estricta deja fuera los precios iguales y conserva el producto 15, que se vendió a $410.

![Árbol y resultado de la consulta 09 en RelaX](evidencias/09-relax.webp)

**SQL equivalente**

```sql
SELECT DISTINCT d.idproducto, d.precio_unitario, r.precio_ref
FROM detalle_venta_3fn AS d
JOIN (SELECT DISTINCT precio_unitario AS precio_ref
      FROM detalle_venta_3fn WHERE idproducto = 10) AS r
  ON d.precio_unitario < r.precio_ref
ORDER BY d.idproducto;
```

![SQL y resultado de la consulta 09 en pgAdmin](evidencias/09-pgadmin.webp)

**Comprobación en PostgreSQL**. Coincide la única fila: producto 15, precio_unitario 410 y precio_ref 450.

| idproducto | precio_unitario | precio_ref |
| --- | --- | --- |
| 15 | 410.00 | 450.00 |


La captura de pgAdmin muestra el resultado y la parte final de la consulta. El bloque SQL y su archivo ejecutable conservan la sentencia completa.

[Archivo SQL ejecutable](consultas/09-reunion-theta.sql)

## 10. Reunión externa izquierda ⟕

¿Qué productos tiene el catálogo y en qué ventas de dos o más unidades aparecen, incluyendo los que carecen de una venta así?

**Expresión para RelaX**

```text
Multiples = σ cantidad >= 2 (detalle_venta_3fn)
π idproducto, nombre_producto, idventa (producto_3fn ⟕ Multiples)
```

Los 12 productos se conservan. En nueve filas idventa vale NULL. La condición de cantidad va en ON para conservar también las filas sin coincidencia.

![Árbol y primera página de la consulta 10 en RelaX](evidencias/10-relax.webp)

![Segunda página de la consulta 10 en RelaX](evidencias/10-relax-pagina-2.webp)

**SQL equivalente**

```sql
SELECT DISTINCT p.idproducto, p.nombre_producto, d.idventa
FROM producto_3fn AS p
LEFT JOIN detalle_venta_3fn AS d
  ON p.idproducto = d.idproducto AND d.cantidad >= 2
ORDER BY p.idproducto, d.idventa;
```

![SQL y resultado de la consulta 10 en pgAdmin](evidencias/10-pgadmin.webp)

**Comprobación en PostgreSQL**. Coinciden los 12 productos y sus valores. RelaX muestra diez filas en la primera página y los productos 20 y 21 en la segunda. En ambos programas hay nueve valores NULL en idventa. Las coincidencias corresponden a las ventas 102, 106 y 109.

| idproducto | nombre_producto | idventa |
| --- | --- | --- |
| 19 | Chamarra Cropped | NULL |
| 14 | Falda Midi | NULL |
| 13 | Sudadera Hoodie | NULL |
| 20 | Short Mezclilla | NULL |
| 18 | Vestido Corto | 109 |
| 11 | Blusa Básica | 102 |
| 16 | Pantalón Palazzo | NULL |
| 15 | Top Tirantes | 106 |
| 12 | Cargo Denim | NULL |
| 10 | Blusa Satinada | NULL |
| 21 | Blazer Ligero | NULL |
| 17 | Cardigan Punto | NULL |

[Archivo SQL ejecutable](consultas/10-reunion-externa.sql)

## 11. Agrupación γ con COUNT

¿Cuántos productos distintos del catálogo hay por color?

**Expresión para RelaX**

```text
γ color_producto; count(idproducto) → productos (producto_3fn)
```

Cada producto tiene una fila en el catálogo. Por eso contar idproducto por grupo da el número de productos de cada color.

![Árbol y resultado de la consulta 11 en RelaX](evidencias/11-relax.webp)

**SQL equivalente**

```sql
SELECT color_producto, COUNT(idproducto) AS productos
FROM producto_3fn
GROUP BY color_producto
ORDER BY color_producto;
```

![SQL y resultado de la consulta 11 en pgAdmin](evidencias/11-pgadmin.webp)

**Comprobación en PostgreSQL**. Coinciden las 8 filas y sus valores en ambos programas. Las diferencias de orden o de formato decimal no alteran los valores.

| color_producto | productos |
| --- | --- |
| Café | 1 |
| Beige | 1 |
| Azul | 2 |
| Negro | 3 |
| Rojo | 1 |
| Gris | 1 |
| Blanco | 2 |
| Crema | 1 |

[Archivo SQL ejecutable](consultas/11-agrupar-catalogo.sql)

## 12. Agrupación γ con SUM

¿Cuántas unidades se vendieron de cada color?

**Expresión para RelaX**

```text
γ color_producto; sum(cantidad) → unidades (producto_3fn ⋈ detalle_venta_3fn)
```

La reunión agrega el color al renglón y SUM acumula las unidades. Blanco suma cuatro unidades, aunque solo hay dos productos blancos.

![Árbol y resultado de la consulta 12 en RelaX](evidencias/12-relax.webp)

**SQL equivalente**

```sql
SELECT p.color_producto, SUM(d.cantidad) AS unidades
FROM producto_3fn AS p
JOIN detalle_venta_3fn AS d USING (idproducto)
GROUP BY p.color_producto
ORDER BY p.color_producto;
```

![SQL y resultado de la consulta 12 en pgAdmin](evidencias/12-pgadmin.webp)

**Comprobación en PostgreSQL**. Coinciden las 8 filas y sus valores en ambos programas. Las diferencias de orden o de formato decimal no alteran los valores.

| color_producto | unidades |
| --- | --- |
| Café | 1 |
| Beige | 1 |
| Azul | 2 |
| Negro | 3 |
| Rojo | 2 |
| Gris | 1 |
| Blanco | 4 |
| Crema | 1 |

[Archivo SQL ejecutable](consultas/12-agrupar-unidades.sql)

## 13. División ÷

¿Qué cantidades por renglón se registraron para todos los productos azules?

**Expresión para RelaX**

```text
Pares = π cantidad, idproducto (detalle_venta_3fn)
Azules = π idproducto (σ color_producto = 'Azul' (producto_3fn))
Pares ÷ Azules
```

El divisor contiene 12 y 20. Ambos productos azules figuran con cantidad 1. La cantidad 2 queda fuera porque no aparece para todos. En SQL, el doble NOT EXISTS pregunta si falta algún azul para esa cantidad.

![Árbol y resultado de la consulta 13 en RelaX](evidencias/13-relax.webp)

**SQL equivalente**

```sql
SELECT DISTINCT d.cantidad
FROM detalle_venta_3fn AS d
WHERE NOT EXISTS (
    SELECT 1 FROM producto_3fn AS p
    WHERE p.color_producto = 'Azul'
      AND NOT EXISTS (
          SELECT 1 FROM detalle_venta_3fn AS v
          WHERE v.cantidad = d.cantidad AND v.idproducto = p.idproducto
      )
)
ORDER BY d.cantidad;
```

![SQL y resultado de la consulta 13 en pgAdmin](evidencias/13-pgadmin.webp)

**Comprobación en PostgreSQL**. Ambos programas devuelven una sola fila con cantidad igual a 1.

| cantidad |
| --- |
| 1 |

La captura de pgAdmin muestra el resultado y la parte final de la consulta. El bloque SQL y su archivo ejecutable conservan la sentencia completa.

[Archivo SQL ejecutable](consultas/13-division.sql)
