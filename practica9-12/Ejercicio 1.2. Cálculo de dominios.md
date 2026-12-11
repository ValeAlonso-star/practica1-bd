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