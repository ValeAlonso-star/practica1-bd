# Cálculo relacional — Práctica 9 (Boutique Style)

## Ejercicio 1.1. Consultas en cálculo de tuplas

### 1. Clientes que han realizado al menos una compra (`EXISTS`)
- **Pregunta del dominio:** ¿Qué clientes registrados tienen al menos una venta asociada en la boutique?
- **Cálculo de tuplas (TRC):**

$$\{ c.\text{nombre}, c.\text{correo} \mid \text{cliente}(c) \land \exists v\, (\text{venta}(v) \land v.\text{idcliente} = c.\text{idcliente}) \}$$

- **Sintaxis para RelaX (pestaña TRC):**
  `{ c.nombre, c.correo | cliente(c) and exists v (venta(v) and v.idcliente = c.idcliente) }`
- **SQL equivalente en PostgreSQL:**
  ```sql
  SELECT c.nombre_cliente, c.correo_cliente
  FROM public.cliente_3fn c
  WHERE EXISTS (
    SELECT 1
    FROM public.venta_3fn v
    WHERE v.idcliente = c.idcliente
  );
  ```

- **Evidencia en RelaX (TRC):**

![Consulta 1 TRC](Evidencias%20calculo.md/imgtrc_1_clientes_con_compra.png)

### 2. Clientes sin ninguna compra registrada (`NOT EXISTS`)
- **Pregunta del dominio:** ¿Qué clientes están registrados pero aún no han realizado ninguna compra?
- **Cálculo de tuplas (TRC):**

$$\{ c.\text{nombre}, c.\text{correo} \mid \text{cliente}(c) \land \neg \exists v\, (\text{venta}(v) \land v.\text{idcliente} = c.\text{idcliente}) \}$$

- **Sintaxis para RelaX (pestaña TRC):**
  `{ c.nombre, c.correo | cliente(c) and not exists v (venta(v) and v.idcliente = c.idcliente) }`
- **SQL equivalente en PostgreSQL:**
  ```sql
  SELECT c.nombre_cliente, c.correo_cliente
  FROM public.cliente_3fn c
  WHERE NOT EXISTS (
    SELECT 1
    FROM public.venta_3fn v
    WHERE v.idcliente = c.idcliente
  );
  ```
  - **Evidencia en RelaX (TRC):**

![Consulta 2 TRC](Evidencias%20calculo.md/imgtrc_2_clientes_sin_compra.png)

### 3. Productos que nunca se han vendido (`NOT EXISTS`)
- **Pregunta del dominio:** ¿Qué productos del catálogo no aparecen en ningún renglón de venta?
- **Cálculo de tuplas (TRC):**

$$\{ p.\text{nombre}, p.\text{color} \mid \text{producto}(p) \land \neg \exists d\, (\text{detalleventa}(d) \land d.\text{idproducto} = p.\text{idproducto}) \}$$

- **Sintaxis para RelaX (pestaña TRC):**
  `{ p.nombre, p.color | producto(p) and not exists d (detalleventa(d) and d.idproducto = p.idproducto) }`
- **SQL equivalente en PostgreSQL:**
  ```sql
  SELECT p.nombre_producto, p.color_producto
  FROM public.producto_3fn p
  WHERE NOT EXISTS (
    SELECT 1
    FROM public.detalle_venta_3fn d
    WHERE d.idproducto = p.idproducto
  );
  ```
  - **Evidencia en RelaX (TRC):**

![Consulta 3 TRC](Evidencias%20calculo.md/imgtrc_3_productos_no_vendidos.png)

### 4. Clientes que han comprado TODOS los productos de un color dado (`NOT EXISTS ... and not exists ...`)
- **Pregunta del dominio:** ¿Qué clientes han comprado todos los productos registrados del color `'Negro'`?
- **Cálculo de tuplas (TRC):**

$$\{ c.\text{nombre} \mid \text{cliente}(c) \land \neg \exists p\, \Big(\text{producto}(p) \land p.\text{color} = \text{'Negro'} \land \neg \exists d\, \big(\text{detalleventa}(d) \land d.\text{idproducto} = p.\text{idproducto} \land \exists v\, (\text{venta}(v) \land v.\text{idventa} = d.\text{idventa} \land v.\text{idcliente} = c.\text{idcliente})\big)\Big) \}$$

- **Sintaxis para RelaX (pestaña TRC):**
  `{ c.nombre | cliente(c) and not exists p (producto(p) and p.color = 'Negro' and not exists d (detalleventa(d) and d.idproducto = p.idproducto and exists v (venta(v) and v.idventa = d.idventa and v.idcliente = c.idcliente))) }`
- **SQL equivalente en PostgreSQL:**
  ```sql
  SELECT c.nombre_cliente
  FROM public.cliente_3fn c
  WHERE NOT EXISTS (
    SELECT 1
    FROM public.producto_3fn p
    WHERE p.color_producto = 'Negro'
      AND NOT EXISTS (
        SELECT 1
        FROM public.detalle_venta_3fn d
        JOIN public.venta_3fn v ON v.idventa = d.idventa
        WHERE d.idproducto = p.idproducto
          AND v.idcliente = c.idcliente
      )
  );
  ```
  - **Evidencia en RelaX (TRC):**

![Consulta 4 TRC](Evidencias%20calculo.md/imgtrc_4_clientes_todos_negro.png)

### 5. Ventas con al menos un renglón de alta cantidad (`EXISTS`)
- **Pregunta del dominio:** ¿Qué ventas (`idventa` y `fecha`) incluyen al menos un producto comprado con `cantidad >= 2` y `preciounitario > 0`?
- **Cálculo de tuplas (TRC):**

$$\{ v.\text{idventa},\, v.\text{fecha} \mid \text{venta}(v) \land \exists d\, (\text{detalleventa}(d) \land d.\text{idventa} = v.\text{idventa} \land d.\text{cantidad} \ge 2 \land d.\text{preciounitario} > 0) \}$$

- **Sintaxis para RelaX (pestaña TRC):**
  `{ v.idventa, v.fecha | venta(v) and exists d (detalleventa(d) and d.idventa = v.idventa and d.cantidad >= 2 and d.preciounitario > 0) }`
- **SQL equivalente en PostgreSQL:**
  ```sql
  SELECT v.idventa, v.fecha
  FROM public.venta_3fn v
  WHERE EXISTS (
    SELECT 1
    FROM public.detalle_venta_3fn d
    WHERE d.idventa = v.idventa
      AND d.cantidad >= 2
      AND d.precio_unitario > 0
  );
  ```markdown
- **Evidencia en RelaX (TRC):**

![Consulta 5 TRC](Evidencias%20calculo.md/imgtrc_5_ventas_alta_cantidad.png)

## Ejercicio 1.2. Cálculo de dominios (DRC)

### Consulta elegida: Consulta 1 — Clientes que han realizado al menos una compra
- **Pregunta del dominio:** ¿Qué clientes registrados tienen al menos una venta asociada en la boutique?
- **Esquema posicional de las relaciones empleadas:**
  - $\text{cliente}(\text{idcliente}, \text{nombre}, \text{correo}, \text{apellidos}, \text{telefono})$
  - $\text{venta}(\text{idventa}, \text{fecha}, \text{idcliente})$

- **Versión en Cálculo Relacional de Dominios (DRC):**

$$\{ \langle n, e \rangle \mid \exists id_c,\, a,\, t\, \big(\text{cliente}(id_c, n, e, a, t) \land \exists id_v,\, f\, (\text{venta}(id_v, f, id_c))\big) \}$$

- **Versión equivalente en Cálculo Relacional de Tuplas (TRC):**

$$\{ c.\text{nombre},\, c.\text{correo} \mid \text{cliente}(c) \land \exists v\, (\text{venta}(v) \land v.\text{idcliente} = c.\text{idcliente}) \}$$

### Comparación y razonamiento

| Aspecto | Cálculo de Tuplas (TRC) | Cálculo de Dominios (DRC) |
| :--- | :--- | :--- |
| **Tipo de variables** | Variables de tupla completa: $c$ (una fila de `cliente`) y $v$ (una fila de `venta`). | Variables atómicas de dominio (valores individuales de columna): $id_c, n, e, a, t$ para `cliente`, e $id_v, f$ para `venta`. |
| **Variables libres (salida)** | Atributos proyectados sobre la variable de tupla: $c.\text{nombre},\, c.\text{correo}$. | Variables escalares de dominio: $\langle n, e \rangle$. |
| **Variables ligadas (cuantificadas)** | Solo la tupla auxiliar $v$ ($\exists v$). | Todos los atributos no proyectados de ambas relaciones ($\exists id_c, a, t$ y $\exists id_v, f$). |
| **Condición de reunión (join)** | Explícita por nombre de atributo: $v.\text{idcliente} = c.\text{idcliente}$. | Implícita por posición al compartir la misma variable $id_c$ en $\text{cliente}(id_c, \dots)$ y $\text{venta}(\dots, id_c)$. |

- **¿Cuál resulta más clara?**
  El **Cálculo Relacional de Tuplas (TRC)** resulta mucho más claro y legible en la práctica. Al referenciar los atributos por su nombre ($c.\text{nombre}$, $v.\text{idcliente}$) en lugar de depender del orden posicional de las columnas, evita tener que declarar y cuantificar variables "de relleno" para cada columna que no se muestra en el resultado ($a, t, id_v, f$), reduciendo errores si el esquema de la tabla tiene muchos atributos o cambia de orden.
  


