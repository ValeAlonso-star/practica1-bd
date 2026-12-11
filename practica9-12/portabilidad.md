# Reporte de Portabilidad SQL: PostgreSQL vs. MariaDB (Esquema 3FN)

## 1. Contexto y alcance
Se evaluó la portabilidad de 5 consultas del conjunto `practica6-8/Ejercicio_2.2/consultas-modificadas` sobre el modelo relacional normalizado en 3FN (`cliente_3fn`, `producto_3fn`, `venta_3fn`, `detalle_venta_3fn`), comparando la ejecución en PostgreSQL (`practica1`) y MariaDB (`portabilidad_bd` en contenedor `bd-portabilidad`).

## 2. Comparativa de ejecución y resultados

| Consulta | Operador / Técnica | Resultado en PostgreSQL (`practica1`) | Resultado en MariaDB (`portabilidad_bd`) | Portabilidad |
| :--- | :--- | :--- | :--- | :--- |
| `05-diferencia.sql` | `EXCEPT` | 3 filas (`10`, `14`, `17`) | 1 fila (`12`) | Sintaxis compatible sin cambios; valores según datos cargados |
| `06-interseccion.sql` | `INTERSECT` | 2 filas (`11`, `15`) | 2 filas (`10`, `13`) | Sintaxis compatible sin cambios; valores según datos cargados |
| `08-reunion-natural.sql` | `JOIN ... USING` | 3 filas (ventas `102`, `106`, `109`) | 2 filas (`100` Ana Torres, `102` Luis Mendoza) | Sintaxis compatible sin cambios; requiere mismos nombres de columna |
| `10-reunion-externa.sql` | `LEFT JOIN ... ON` | 12 filas (incluye `[null]`) | 4 filas (incluye `NULL`) | Sintaxis compatible; mantener filtro en `ON` conserva filas sin coincidencia |
| `13-division.sql` | Doble `NOT EXISTS` | 1 fila (`cantidad = 1`) | 1 fila (`cantidad = 1`) | Alta portabilidad; subconsultas correlacionadas estándar |

## 3. Observaciones técnicas
- **Metacomandos de cliente:** las líneas `\echo` presentes en los archivos `.sql` corresponden al cliente `psql` y se omitieron para ejecutar SQL puro en ambos motores.
- **Conjunto de datos:** las diferencias en las filas devueltas responden a que `practica1` (PostgreSQL) y `portabilidad_bd` (MariaDB) contienen muestras distintas de registros en las tablas en 3FN.
- **Ordenamiento de nulos:** en `10-reunion-externa.sql`, los valores nulos en `idventa` se presentan como `[null]` en PostgreSQL y `NULL` en MariaDB.
