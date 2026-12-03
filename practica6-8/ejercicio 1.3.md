## Ejercicio 1.3 — Formas normales, BCNF, reunión sin pérdida y migración (Boutique Style)

### 1. Forma normal de cada tabla actual del dominio

A partir de las relaciones actuales del dominio **Boutique Style** (incluyendo las tablas normalizadas de referencia `cliente_3fn`, `producto_3fn` y `detalle_venta_3fn`, además de la relación desnormalizada de prueba `venta_producto_cliente_desnorm`):

* **`cliente_3fn` (`idcliente`, `nombre_cliente`, `correo_cliente`):** Cumple **1FN**, **2FN**, **3FN** y **BCNF**. Cada atributo es atómico, la llave primaria es `idcliente` (sin dependencias parciales) y no existen dependencias transitivas; además, los determinantes de sus dependencias funcionales (`idcliente` y `correo_cliente`) son claves candidatas.
* **`producto_3fn` (`idproducto`, `nombre_producto`, `color_producto`):** Cumple **1FN**, **2FN**, **3FN** y **BCNF**. Sus atributos son atómicos, `idproducto` determina funcionalmente a `nombre_producto` y `color_producto`, y no hay atributos no clave dependientes entre sí ni determinantes que no sean superclave.
* **`venta` / `vta_desnorm` (`idventa`, `fecha`, `idcliente`):** Cumple **1FN**, **2FN**, **3FN** y **BCNF**. `idventa` identifica cada venta de forma única y `idcliente` referencia a la entidad de clientes mediante llave foránea sin redundancia de datos del cliente.
* **`detalle_venta_3fn` / `renglon_vta_desnorm` (`id_renglon`, `idventa`, `idproducto`, `cantidad`, `precio_unitario`):** Cumple **1FN**, **2FN**, **3FN** y **BCNF**. Cada renglón es atómico, depende completamente de su clave y enlaza `idventa` e `idproducto` mediante llaves foráneas.
* **`venta_producto_cliente_desnorm` (`id_renglon`, `idventa`, `fecha`, `idcliente`, `nombre_cliente`, `correo_cliente`, `idproducto`, `nombre_producto`, `color_producto`, `cantidad`, `precio_unitario`):** Cumple **1FN** (valores atómicos), pero **no cumple 2FN ni 3FN** (ni **BCNF**). Presenta dependencias transitivas y redundancia: `idventa -> fecha, idcliente`, `idcliente -> nombre_cliente, correo_cliente` y `idproducto -> nombre_producto, color_producto` dependen de atributos distintos a la clave primaria `id_renglon`, lo que provoca anomalías de inserción, actualización y borrado.

---

### 2. Demostración de 3FN (cierres de atributos) y normalización paso a paso hacia BCNF

#### Demostración de 3FN en el esquema normalizado
Una relación $R$ está en **Tercera Forma Normal (3FN)** si está en **2FN** y, para cada dependencia funcional no trivial $X \to A$ en $R$, se cumple que:
* $X$ es una **superclave** de $R$, **o**
* $A$ es un **atributo primo** (parte de alguna clave candidata de $R$).

Calculando los cierres de atributos sobre las relaciones normalizadas:
* En `cliente_3fn`:
  * $\{idcliente\}^+ = \{idcliente, nombre\_cliente, correo\_cliente\}$ (superclave).
  * $\{correo\_cliente\}^+ = \{correo\_cliente, idcliente, nombre\_cliente\}$ (clave candidata / superclave).
  * Todas las dependencias tienen determinante superclave, por lo que cumple **3FN** y **BCNF**.
* En `producto_3fn`:
  * $\{idproducto\}^+ = \{idproducto, nombre\_producto, color\_producto\}$ (superclave).
  * Su única dependencia no trivial parte de una superclave, por lo que cumple **3FN** y **BCNF**.
* En `vta_desnorm`:
  * $\{idventa\}^+ = \{idventa, fecha, idcliente\}$ (superclave).
  * Cumple **3FN** y **BCNF**.
* En `renglon_vta_desnorm`:
  * $\{id\_renglon\}^+ = \{id\_renglon, idventa, idproducto, cantidad, precio\_unitario\}$ (superclave).
  * Cumple **3FN** y **BCNF**.

#### Normalización paso a paso desde `venta_producto_cliente_desnorm` hasta BCNF
Partimos de la relación desnormalizada $R_0$ con clave primaria $id\_renglon$ y dependencias funcionales:
* $f_1: id\_renglon \to idventa, fecha, idcliente, nombre\_cliente, correo\_cliente, idproducto, nombre\_producto, color\_producto, cantidad, precio\_unitario$
* $f_2: idventa \to fecha, idcliente$
* $f_3: idcliente \to nombre\_cliente, correo\_cliente$
* $f_4: correo\_cliente \to idcliente$
* $f_5: idproducto \to nombre\_producto, color\_producto$

1. **Paso 1 — Separar atributos de producto ($f_5$):** Se extrae $R_{1a} = \{idproducto, nombre\_producto, color\_producto\}$ (clave `idproducto`) y queda $R_{1b}$ con el resto de atributos.
2. **Paso 2 — Separar atributos de cliente ($f_3, f_4$):** A partir de $R_{1b}$, se extrae $R_{2a} = \{idcliente, nombre\_cliente, correo\_cliente\}$ (claves candidatas `idcliente` y `correo_cliente`) y queda $R_{2b}$.
3. **Paso 3 — Separar encabezado de venta ($f_2$):** A partir de $R_{2b}$, se extrae $R_{3a} = \{idventa, fecha, idcliente\}$ (clave `idventa`, `idcliente` como FK) y queda $R_{3b} = \{id\_renglon, idventa, idproducto, cantidad, precio\_unitario\}$ (clave `id_renglon`, con `idventa` e `idproducto` como FKs).

**Verificación de BCNF:** En cada tabla resultante (`prod_desnorm`, `cli_desnorm`, `vta_desnorm` y `renglon_vta_desnorm`), el lado izquierdo de toda dependencia funcional no trivial es superclave de su respectiva relación, por lo que el esquema final está en **BCNF** (y por tanto también en **3FN**, **2FN** y **1FN**).

---

### 3. Reunión sin pérdida y preservación de dependencias

Una descomposición binaria de una relación $R$ en $R_1$ y $R_2$ tiene **reunión sin pérdida** si el conjunto de atributos comunes $R_1 \cap R_2$ es superclave de $R_1$ o de $R_2$. Además, **preserva las dependencias** si todas las dependencias funcionales originales se mantienen o pueden derivarse a partir de las dependencias de las tablas resultantes.

| Paso | Descomposición | Atributos comunes ($R_1 \cap R_2$) | Cierre del atributo común | Reunión sin pérdida | Preservación de dependencias |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | $R_0 \to R_{1a}, R_{1b}$ | $\{idproducto\}$ | $\{idproducto\}^+ = R_{1a}$ (superclave de $R_{1a}$) | **Sí** | **Sí** ($f_5$ en $R_{1a}$; resto en $R_{1b}$) |
| 2 | $R_{1b} \to R_{2a}, R_{2b}$ | $\{idcliente\}$ | $\{idcliente\}^+ = R_{2a}$ (superclave de $R_{2a}$) | **Sí** | **Sí** ($f_3, f_4$ en $R_{2a}$; transitivas derivables) |
| 3 | $R_{2b} \to R_{3a}, R_{3b}$ | $\{idventa\}$ | $\{idventa\}^+ = R_{3a}$ (superclave de $R_{3a}$) | **Sí** | **Sí** ($f_2$ en $R_{3a}$; renglón en $R_{3b}$) |

Al realizar el `JOIN` de las tablas normalizadas por sus llaves (`idproducto`, `idcliente`, `idventa`), se reconstruyen exactamente las mismas filas originales sin tuplas espurias ni pérdida de información.

---

### 4. Migración en SQL y verificación

El script completo de creación y migración con `INSERT INTO ... SELECT` se encuentra en `practica6-8/migraciones/01-migracion-formas-normales.sql` y las evidencias de ejecución y conteo de filas se encuentran en `practica6-8/evidencias/`.

```sql
BEGIN;

CREATE TABLE IF NOT EXISTS prod_desnorm (
    idproducto      INT PRIMARY KEY,
    nombre_producto VARCHAR(100) NOT NULL,
    color_producto  VARCHAR(40) NOT NULL
);

CREATE TABLE IF NOT EXISTS cli_desnorm (
    idcliente       INT PRIMARY KEY,
    nombre_cliente  VARCHAR(100) NOT NULL,
    correo_cliente  VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS vta_desnorm (
    idventa   INT PRIMARY KEY,
    fecha     DATE NOT NULL,
    idcliente INT NOT NULL REFERENCES cli_desnorm(idcliente)
);

CREATE TABLE IF NOT EXISTS renglon_vta_desnorm (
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
