# Trabajo por integrante — Boutique Style

**Nombre y firma:** Irvin Martinez Gonzalez  
**Fecha:** 3 de diciembre de 2026

Consultas individuales sobre la muestra de Boutique Style cargada en RelaX y en la base `boutique_2_2` de PostgreSQL. Cada tabla de la muestra contiene 12 filas. Las tres consultas plantean preguntas diferentes de las consultas del equipo de la Parte 2.2. La tercera utiliza reunión externa izquierda.

## Consulta 1. Importe de cada venta

**Pregunta:** ¿Cuál es el importe vendido por cada venta?

### Álgebra relacional en RelaX

```text
Importes = π idventa, cantidad * precio_unitario → subtotal (detalle_venta_3fn)
γ idventa; sum(subtotal) → importe_venta (Importes)
```

Primero calculo el subtotal de cada renglón multiplicando la cantidad por su precio unitario. Después agrupo por venta y sumo sus subtotales. El operador de agrupación `γ` obtiene el importe de cada venta.

### Capturas de RelaX: árbol y resultado

![Consulta 1: árbol y primera página](../evidencias/irvin/01-relax-1.webp)

![Consulta 1: segunda página del resultado](../evidencias/irvin/01-relax-2.webp)

### SQL equivalente

```sql
SELECT
    idventa,
    SUM(cantidad * precio_unitario) AS importe_venta
FROM detalle_venta_3fn
GROUP BY idventa
ORDER BY idventa;
```

![Consulta 1 en PostgreSQL](../evidencias/irvin/01-pgadmin.webp)

**Comprobación:** RelaX y PostgreSQL devuelven 12 ventas con los mismos importes:

| idventa | importe_venta |
| --- | ---: |
| 101 | 450 |
| 102 | 900 |
| 103 | 780 |
| 104 | 650 |
| 105 | 540 |
| 106 | 820 |
| 107 | 960 |
| 108 | 490 |
| 109 | 1120 |
| 110 | 710 |
| 111 | 580 |
| 112 | 890 |

Los decimales `.00` de PostgreSQL representan los mismos valores que muestra RelaX.

## Consulta 2. Clientes que compraron productos blancos

**Pregunta:** ¿Qué clientes compraron productos blancos?

### Álgebra relacional en RelaX

```text
Blancos = σ color_producto = 'Blanco' (producto_3fn)
π idcliente, nombre_cliente (((cliente_3fn ⋈ venta_3fn) ⋈ detalle_venta_3fn) ⋈ Blancos)
```

Selecciono los productos blancos y relaciono sus detalles de venta con las ventas y los clientes. Finalmente proyecto el identificador y el nombre de cada cliente. La proyección del álgebra elimina duplicados; en SQL utilizo `DISTINCT` para conservar ese comportamiento.

### Captura de RelaX: árbol y resultado

![Consulta 2 en RelaX](../evidencias/irvin/02-relax.webp)

### SQL equivalente

```sql
SELECT DISTINCT
    c.idcliente,
    c.nombre_cliente
FROM cliente_3fn AS c
JOIN venta_3fn AS v
    ON v.idcliente = c.idcliente
JOIN detalle_venta_3fn AS d
    ON d.idventa = v.idventa
JOIN producto_3fn AS p
    ON p.idproducto = d.idproducto
WHERE p.color_producto = 'Blanco'
ORDER BY c.idcliente;
```

![Consulta 2 en PostgreSQL](../evidencias/irvin/02-pgadmin.webp)

**Comprobación:** ambos devuelven las mismas dos filas:

| idcliente | nombre_cliente |
| --- | --- |
| 2 | Sofía Mendoza |
| 6 | Mariana Castro |

## Consulta 3. Compras de productos negros, conservando todos los clientes

**Pregunta:** ¿Qué compras de productos negros tiene cada cliente, incluyendo a quienes no tienen una compra así?

### Álgebra relacional en RelaX

```text
Negros = σ color_producto = 'Negro' (producto_3fn)
ComprasNegras = π idcliente, idventa, nombre_producto ((venta_3fn ⋈ detalle_venta_3fn) ⋈ Negros)
π idcliente, nombre_cliente, idventa, nombre_producto (cliente_3fn ⟕ ComprasNegras)
```

Selecciono los productos negros y obtengo sus compras. Luego uso una reunión externa izquierda `⟕` para conservar todos los clientes. Si un cliente no tiene una compra de ese color, su venta y producto aparecen como `null`. Esto no significa que nunca haya comprado: únicamente indica que no hay una compra de productos negros en la muestra.

### Capturas de RelaX: árbol y resultado

![Consulta 3: árbol y primera página](../evidencias/irvin/03-relax-1.webp)

![Consulta 3: segunda página del resultado](../evidencias/irvin/03-relax-2.webp)

### SQL equivalente

```sql
SELECT DISTINCT
    c.idcliente,
    c.nombre_cliente,
    n.idventa,
    n.nombre_producto
FROM cliente_3fn AS c
LEFT JOIN (
    SELECT
        v.idcliente,
        v.idventa,
        p.nombre_producto
    FROM venta_3fn AS v
    JOIN detalle_venta_3fn AS d
        ON d.idventa = v.idventa
    JOIN producto_3fn AS p
        ON p.idproducto = d.idproducto
    WHERE p.color_producto = 'Negro'
) AS n
    ON n.idcliente = c.idcliente
ORDER BY c.idcliente, n.idventa, n.nombre_producto;
```

![Consulta 3 en PostgreSQL](../evidencias/irvin/03-pgadmin.webp)

**Comprobación:** RelaX muestra 12 filas y PostgreSQL devuelve los 12 clientes. Las tres compras de productos negros son:

| idcliente | nombre_cliente | idventa | nombre_producto |
| --- | --- | --- | --- |
| 1 | Valeria Alonso | 101 | Blusa Satinada |
| 4 | Renata Ortiz | 104 | Sudadera Hoodie |
| 10 | Lucía Delgado | 110 | Chamarra Cropped |

Los otros nueve clientes permanecen en el resultado con `null` en `idventa` y `nombre_producto`. El filtro del color se aplica dentro de la subconsulta para conservarlos.

## Explicación de una descomposición de la Parte 1

Elegí el primer paso del ejercicio 1.3 del equipo: separar los datos del producto de `venta_producto_cliente_desnorm`.

En la tabla original, cada renglón incluía datos de la venta, del cliente y del producto. Si el mismo producto aparecía en varias ventas, su nombre y su color se repetían. Eso podía causar inconsistencias: al cambiar el nombre de un producto, habría que corregir todos los renglones donde apareciera.

La dependencia funcional que usamos es:

```text
idproducto → nombre_producto, color_producto
```

Esto significa que el identificador del producto determina su nombre y color, independientemente de la venta. Por eso se extraen estos atributos en una relación propia:

```text
prod_desnorm(idproducto, nombre_producto, color_producto)
```

En la relación restante se conserva `idproducto` para enlazar cada renglón con su producto; el nombre y el color dejan de repetirse allí. Así puedo modificar los datos del producto en un solo lugar. La cantidad y el precio unitario de la operación siguen en el detalle, porque describen la venta de ese producto.

La descomposición tiene reunión sin pérdida: las dos relaciones comparten `idproducto`, que es clave de `prod_desnorm`. Al reunirlas por ese identificador puedo reconstruir los renglones originales sin inventar combinaciones. Además, la dependencia del nombre y color queda preservada en la tabla de productos, donde su determinante es clave; bajo las dependencias planteadas, esta relación cumple BCNF.

La descomposición completa del equipo también separa clientes, encabezados de venta y renglones. Para mis consultas usé las tablas de la muestra con sufijo `_3fn`; `producto_3fn` contiene los mismos tres atributos de producto que se separan en este paso.

**Fuente del equipo:** [Ejercicio 1.3, sección “Normalización paso a paso”, paso 1](https://github.com/ValeAlonso-star/practica1-bd/blob/practica6-8/practica6-8/ejercicio%201.3.md). Versión consultada el 3 de diciembre de 2026; SHA del archivo: `11a44053d2ba8c914e50b4fbb05d4d774a780e36`.

**Firma:** Irvin Martinez Gonzalez
