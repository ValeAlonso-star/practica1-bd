# Trabajo Individual — Consultas SQL, Álgebra/Cálculo Relacional y Disparadores

**Integrante:** Irvin Martinez Gonzalez  
**Base de datos:** `boutique_style` (PostgreSQL)

---

## 1. Consultas propias

### Consulta 01

- **Pregunta:** ¿Qué detalles de venta tienen un importe mayor a $1,000?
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

**Expresión en Cálculo Relacional de Tuplas:**

```text
{ (d.idventa, d.idproducto, d.cantidad,
   d.precio_unitario, d.cantidad * d.precio_unitario)
  | detalle_venta_3fn(d)
    ∧ d.cantidad * d.precio_unitario > 1000 }
```

**Evidencia y resultado:** 1 fila.

![Consulta 01 - Irvin Martinez](01-irvinmartinez.webp)

---

### Consulta 02 *(Subconsulta correlacionada con `NOT EXISTS`)*

- **Pregunta:** ¿Qué productos tienen un color registrado que ningún otro producto del catálogo tiene?
- **Justificación de correlación:** La subconsulta busca otro producto del mismo color utilizando `p.color_producto` y `p.idproducto` de cada fila de la consulta exterior. `NOT EXISTS` conserva los productos que no tienen otro producto del mismo color.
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

**Expresión en Cálculo Relacional de Tuplas:**

`noNulo(x)` significa que el valor está registrado (`IS NOT NULL`).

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

**Evidencia y resultado:** 5 filas.

![Consulta 02 - Irvin Martinez](02-irvinmartinez.webp)

---

### Consulta 03 *(Subconsulta correlacionada con `EXISTS`)*

- **Pregunta:** ¿Qué productos se vendieron a un precio menor que otro producto del mismo color, y cuáles son esos precios registrados?
- **Justificación de correlación:** La subconsulta depende de `p.color_producto`, `p.idproducto` y `d.precio_unitario` de la consulta exterior para buscar otro producto del mismo color con un precio registrado mayor.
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

**Expresión en Cálculo Relacional de Tuplas:**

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

**Evidencia y resultado:** 4 filas.

![Consulta 03 - Irvin Martinez](03-irvinmartinez.webp)

---

## 2. Explicación de un disparador (*trigger*) del equipo

El disparador `trg_validar_detalle_venta` revisa cada fila de `detalle_venta` antes de insertarla o actualizar sus columnas `cantidad` o `precio` (`BEFORE`, `FOR EACH ROW`). Su función utiliza `NEW` para comprobar que la cantidad sea mayor que cero y el precio no sea negativo, y rechaza también los valores nulos. Si encuentra un dato inválido, ejecuta `RAISE EXCEPTION` con un mensaje y cancela la operación; si los datos cumplen las reglas, permite guardarlos. Así evita registrar detalles de venta con cantidades o precios inválidos.

---
