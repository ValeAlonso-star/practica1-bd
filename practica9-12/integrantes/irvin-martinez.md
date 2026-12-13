# Trabajo Individual — Consultas SQL, Álgebra/Cálculo Relacional y Disparadores

**Integrante:** Irvin Martinez Gonzalez  
**Base de datos:** `boutique_2_2` (PostgreSQL, pgAdmin 4)  
**Proyecto:** Boutique Style  
**Fecha de ejecución:** 12 de diciembre de 2026

---

## 1. Consultas propias

### Consulta 01 *(Selección con importe calculado)*

- **Pregunta:** ¿Qué detalles de venta tienen un importe mayor a $1,000?
- **Funcionamiento:** Multiplico la cantidad por el precio unitario de cada renglón y selecciono los detalles cuyo importe supera $1,000. El importe corresponde al renglón, y no necesariamente al total de una venta que tenga varios renglones.
- **Consulta SQL:**

```sql
SELECT idventa,
       idproducto,
       cantidad,
       precio_unitario,
       cantidad * precio_unitario AS importe
FROM detalle_venta_3fn
WHERE cantidad * precio_unitario > 1000
ORDER BY idventa, idproducto;
```

**Expresión en Cálculo Relacional de Tuplas (TRC):**

```text
{ (d.idventa, d.idproducto, d.cantidad,
   d.precio_unitario, d.cantidad * d.precio_unitario)
  | detalle_venta_3fn(d)
    ∧ d.cantidad * d.precio_unitario > 1000 }
```

La variable `d` representa un renglón de `detalle_venta_3fn`. La condición exige que el producto de cantidad y precio unitario sea mayor a 1,000; el último valor de salida corresponde a la columna calculada `importe`.

**Evidencia y resultado:** Se obtuvo **1 fila** en la base.

| idventa | idproducto | cantidad | precio_unitario | importe |
| --- | --- | --- | --- | --- |
| 109 | 18 | 2 | 560.00 | 1120.00 |

**Comprobación:** El detalle de la venta 109 y el producto 18 cumple porque `2 × 560.00 = 1120.00`, importe mayor a $1,000. El resultado coincide con la captura de pgAdmin.

![Consulta 01 - Irvin Martinez](01-irvinmartinez.webp)

---

### Consulta 02 *(Subconsulta correlacionada con NOT EXISTS)*

- **Pregunta:** ¿Qué productos tienen un color registrado que ningún otro producto del catálogo tiene?
- **Justificación de correlación:** Para cada producto externo `p`, la subconsulta busca otro producto `p2` del mismo color y con un identificador diferente. Depende de `p.color_producto` y `p.idproducto`, por lo que está correlacionada. `NOT EXISTS` conserva el producto cuando no encuentra otro que comparta su color. Los colores nulos se excluyen con `IS NOT NULL`.
- **Consulta SQL:**

```sql
SELECT p.idproducto,
       p.nombre_producto,
       p.color_producto
FROM producto_3fn p
WHERE p.color_producto IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM producto_3fn p2
      WHERE p2.color_producto = p.color_producto
        AND p2.idproducto <> p.idproducto
  )
ORDER BY p.idproducto;
```

**Expresión en Cálculo Relacional de Tuplas (TRC):**

Se usa `noNulo(x)` como abreviatura de «x tiene un valor registrado», equivalente a `x IS NOT NULL` en SQL.

```text
{ (p.idproducto, p.nombre_producto, p.color_producto)
  | producto_3fn(p)
    ∧ noNulo(p.color_producto)
    ∧ ¬∃p2 (
        producto_3fn(p2)
        ∧ p2.color_producto = p.color_producto
        ∧ p2.idproducto ≠ p.idproducto
    ) }
```

La expresión indica que no debe existir otro producto distinto con el mismo color. La condición sobre el identificador evita que un producto se compare consigo mismo.

**Evidencia y resultado:** Se obtuvieron **5 filas** en la base.

| idproducto | nombre_producto | color_producto |
| --- | --- | --- |
| 14 | Falda Midi | Café |
| 16 | Pantalón Palazzo | Beige |
| 17 | Cardigan Punto | Gris |
| 18 | Vestido Corto | Rojo |
| 21 | Blazer Ligero | Crema |

**Comprobación:** En el catálogo utilizado, Café, Beige, Gris, Rojo y Crema aparecen en un solo producto cada uno. Negro, Blanco y Azul aparecen en varios productos y quedan excluidos. Los cinco productos coinciden con la captura de pgAdmin.

![Consulta 02 - Irvin Martinez](02-irvinmartinez.webp)

---

### Consulta 03 *(Subconsulta correlacionada con EXISTS)*

- **Pregunta:** ¿Qué productos se vendieron a un precio menor que otro producto del mismo color, y cuáles son esos precios registrados?
- **Justificación de correlación:** Por cada producto `p` y precio de venta `d.precio_unitario`, la subconsulta busca un producto diferente `p2` del mismo color con un precio registrado mayor en `d2`. La subconsulta utiliza `p.color_producto`, `p.idproducto` y `d.precio_unitario` de la consulta exterior. `DISTINCT` evita repetir una misma combinación de producto y precio si aparece en varias ventas.
- **Consulta SQL:**

```sql
SELECT DISTINCT p.idproducto,
                p.nombre_producto,
                p.color_producto,
                d.precio_unitario
FROM producto_3fn p
INNER JOIN detalle_venta_3fn d
    ON d.idproducto = p.idproducto
WHERE EXISTS (
    SELECT 1
    FROM producto_3fn p2
    INNER JOIN detalle_venta_3fn d2
        ON d2.idproducto = p2.idproducto
    WHERE p2.color_producto = p.color_producto
      AND p2.idproducto <> p.idproducto
      AND d2.precio_unitario > d.precio_unitario
)
ORDER BY p.idproducto, d.precio_unitario;
```

**Expresión en Cálculo Relacional de Tuplas (TRC):**

```text
{ (p.idproducto, p.nombre_producto,
   p.color_producto, d.precio_unitario)
  | producto_3fn(p)
    ∧ detalle_venta_3fn(d)
    ∧ d.idproducto = p.idproducto
    ∧ ∃p2 ∃d2 (
        producto_3fn(p2)
        ∧ detalle_venta_3fn(d2)
        ∧ d2.idproducto = p2.idproducto
        ∧ p2.color_producto = p.color_producto
        ∧ p2.idproducto ≠ p.idproducto
        ∧ d2.precio_unitario > d.precio_unitario
    ) }
```

La expresión produce un conjunto de productos y precios para los que existe una comparación válida con otro producto. Las relaciones ligan todas las variables; al tratarse de un conjunto, los duplicados se eliminan como con `DISTINCT` en SQL. Las comparaciones se aplican a colores y precios registrados, como en la carga utilizada.

**Evidencia y resultado:** Se obtuvieron **4 filas** en la base.

| idproducto | nombre_producto | color_producto | precio_unitario |
| --- | --- | --- | --- |
| 10 | Blusa Satinada | Negro | 450.00 |
| 13 | Sudadera Hoodie | Negro | 650.00 |
| 15 | Top Tirantes | Blanco | 410.00 |
| 20 | Short Mezclilla | Azul | 580.00 |

**Comprobación:** En los datos utilizados, Blusa Satinada ($450) y Sudadera Hoodie ($650) se comparan con Chamarra Cropped ($710), también negra. Top Tirantes ($410) se compara con Blusa Básica ($450), ambas blancas. Short Mezclilla ($580) se compara con Cargo Denim ($780), ambos azules. Cada fila tiene otro producto del mismo color con un precio mayor, y las cuatro filas coinciden con la captura de pgAdmin.

![Consulta 03 - Irvin Martinez](03-irvinmartinez.webp)

---

## 2. Explicación de un disparador (*trigger*) del equipo

**Disparador elegido:** `trg_validar_detalle_venta`, asociado a `public.fn_validar_detalle_venta()`.

Este disparador funciona como una revisión antes de guardar un detalle de venta. En los scripts del equipo está definido sobre `public.detalle_venta`, que utiliza la columna `precio`. Se activa antes de una inserción y antes de una actualización que incluya las columnas `cantidad` o `precio`, mediante `BEFORE INSERT OR UPDATE OF cantidad, precio`.

La función revisa los valores nuevos con `NEW`. Primero comprueba que la cantidad tenga un valor y sea mayor que cero. Después comprueba que el precio tenga un valor y sea mayor o igual que cero. Si encuentra una cantidad inválida o un precio inválido, ejecuta `RAISE EXCEPTION` con un mensaje que explica el problema y la sentencia no se completa. Si ambos valores son válidos, devuelve `NEW` para permitir la operación.

Por ejemplo, un detalle con cantidad 2 y precio 560 pasa esta validación, mientras que una cantidad de 0 o un precio de -10 provoca un rechazo. Estos ejemplos explican la regla; las capturas anteriores corresponden a las consultas y no constituyen pruebas del disparador.

Es un disparador por fila (`FOR EACH ROW`), por lo que una sentencia que inserte cien mil detalles ejecutaría esta revisión cien mil veces. Me sirve para entender que una validación en la base se aplica aunque la información llegue desde programas diferentes. Para estas dos condiciones concretas también podrían utilizarse restricciones `NOT NULL` y `CHECK`; el disparador del equipo permite personalizar los mensajes de rechazo.

**Código del equipo consultado:** [definición del disparador](https://github.com/ValeAlonso-star/practica1-bd/blob/practica9-12/practica9-12/migraciones/04_disparadores.sql) y [función de validación](https://github.com/ValeAlonso-star/practica1-bd/blob/practica9-12/practica9-12/migraciones/03_funciones_y_procedimientos.sql).

---

**Sentencias ejecutables:** [irvin-consultas.sql](irvin-consultas.sql). Contiene las tres consultas en orden para incorporarlas a la ejecución del contenedor del equipo.

**Autor:** Irvin Martinez Gonzalez.

**Uso de IA generativa:** Se utilizó como apoyo para preparar y explicar las consultas y organizar el documento. Los resultados se transcribieron de las ejecuciones realizadas en pgAdmin y mostradas en las evidencias.
