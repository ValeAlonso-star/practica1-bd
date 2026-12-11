# Ejercicio 3.3. Rendimiento — Boutique Style

**Base:** `boutique_2_2` · **Gestor:** PostgreSQL (pgAdmin 4) · **Fecha de pruebas:** 10/12/2026.

## Preparación de datos

Se retomó la consulta 04 del ejercicio 3.1 (precios entre $300 y $800). Se creó una tabla independiente con 120,000 registros sintéticos a partir de los 12 detalles de venta originales. No se modificaron las tablas originales. Los precios se desplazaron $600 salvo cada centésima repetición para obtener un filtro selectivo. Se actualizaron las estadísticas antes de medir.

```sql
CREATE TABLE detalle_venta_rendimiento AS
SELECT d.idventa + g.n * 1000 AS idventa,
       d.idproducto, d.cantidad,
       CASE WHEN g.n % 100 = 0 THEN d.precio_unitario
            ELSE d.precio_unitario + 600 END AS precio_unitario
FROM detalle_venta_3fn d
CROSS JOIN generate_series(1, 10000) AS g(n);

ANALYZE detalle_venta_rendimiento;
SELECT COUNT(*) AS total_registros FROM detalle_venta_rendimiento;
```

Resultado: **120,000 registros** (12 × 10,000). El filtro devuelve 1,000 registros (0.8333%).

![01-generacion](evidencias/3.3/01-generacion.png)

## 1. Plan real antes del índice

```sql
EXPLAIN ANALYZE
SELECT idventa, idproducto, cantidad, precio_unitario
FROM detalle_venta_rendimiento
WHERE precio_unitario BETWEEN 300 AND 800
ORDER BY precio_unitario;
```

Extracto del plan observado (las capturas conservan la salida original; las líneas truncadas se resumen sin completar valores invisibles):

```text
Sort (cost=2616.69..2619.14 rows=980 width=17) (actual time=20.463..20.494 rows=1000.00 loops=1)
  Sort Key: precio_unitario
  Sort Method: quicksort  Memory: 64kB
  Buffers: shared hit=768
  -> Seq Scan on detalle_venta_rendimiento
     Filter: ((precio_unitario >= '300'::numeric) AND (precio_unitario <= '800'::numeric))
     Rows Removed by Filter: 119000
     Buffers: shared hit=768
Planning:
  Buffers: shared hit=22
Planning Time: 1.114 ms
Execution Time: 20.538 ms
```

![02-sin-indice](evidencias/3.3/02-sin-indice.png)

## 2. Creación del índice y plan posterior

```sql
CREATE INDEX idx_rendimiento_precio
ON detalle_venta_rendimiento (precio_unitario);
ANALYZE detalle_venta_rendimiento;
SELECT indexname, indexdef FROM pg_indexes
WHERE tablename = 'detalle_venta_rendimiento';
```

Se comprobó la existencia de `idx_rendimiento_precio`, de tipo B-tree, y se ejecutó `ANALYZE`.

![03-creacion-indice](evidencias/3.3/03-creacion-indice.png)

Se repitió exactamente la consulta del apartado 1:

```sql
EXPLAIN ANALYZE
SELECT idventa, idproducto, cantidad, precio_unitario
FROM detalle_venta_rendimiento
WHERE precio_unitario BETWEEN 300 AND 800
ORDER BY precio_unitario;
```

Primera medición con índice: el plan cambió a `Sort → Bitmap Heap Scan → Bitmap Index Scan`. El ordenamiento reportó 1,000 filas, 0.520..0.554 ms de tiempo del operador y `Buffers: shared hit=106 read=5`. La captura no muestra el `Execution Time` final, por lo que ese tiempo no se usa en el cálculo de mejora.

![04-con-indice-inicial](evidencias/3.3/04-con-indice-inicial.png)

Segunda medición con índice, realizada después de la inserción de prueba y su reversión. Extracto visible:

```text
Sort Method: quicksort  Memory: 64kB
Buffers: shared hit=216
-> Bitmap Heap Scan on detalle_venta_rendimiento
   Recheck Cond: ((precio_unitario >= '300'::numeric) AND (precio_unitario <= '800'::numeric))
   Heap Blocks: exact=182
   Buffers: shared hit=216
   -> Bitmap Index Scan on idx_rendimiento_precio
      Index Cond: ((precio_unitario >= '300'::numeric) AND (precio_unitario <= '800'::numeric))
      Index Searches: 1
      Buffers: shared hit=34
Planning Time: 0.269 ms
Execution Time: 1.438 ms
```

El `Bitmap Index Scan` reportó 11,000 entradas candidatas y el `Bitmap Heap Scan` devolvió 1,000 filas visibles. La diferencia es compatible con las entradas físicas de la inserción revertida que aún no se habían limpiado; no implica que se hayan conservado las filas insertadas. No se verificó por separado el estado físico de esas entradas. Las dos primeras líneas de esta segunda captura no son visibles; no se inventan.

![09-con-indice-final](evidencias/3.3/09-con-indice-final.png)

## 3. Comparación de operadores y tiempos

| Indicador | Sin índice | Con índice (segunda medición) |
|---|---:|---:|
| Registros visibles de la tabla | 120,000 | 120,000 |
| Filas resultado | 1,000 | 1,000 |
| Operadores | Seq Scan + Sort | Bitmap Index Scan + Bitmap Heap Scan + Sort |
| Planning Time | 1.114 ms | 0.269 ms |
| Execution Time | 20.538 ms | 1.438 ms |
| Accesos a bloques compartidos del nodo superior | 768 | 216 |

- Factor de mejora observado: 20.538 / 1.438 = **14.28 veces**.
- Reducción del tiempo: (20.538 − 1.438) / 20.538 × 100 = **93.00%**.
- El índice localiza los candidatos por precio y el acceso bitmap recupera las filas de la tabla, evitando revisar secuencialmente todas las filas visibles. El ordenamiento se conserva.
- La primera medición indexada reportó 111 accesos a bloques compartidos; la segunda, 216. No se mezclan esos valores como si fueran una sola ejecución. Son mediciones individuales, no promedios; la caché y el estado físico tras el ROLLBACK pueden afectar los tiempos.

## 4. Consulta que no aprovecha el índice

```sql
EXPLAIN ANALYZE
SELECT idventa, idproducto, cantidad, precio_unitario
FROM detalle_venta_rendimiento
WHERE precio_unitario + 0 BETWEEN 300 AND 800
ORDER BY precio_unitario;
```

El índice está definido sobre `precio_unitario`, no sobre la expresión `precio_unitario + 0`. El optimizador eligió `Seq Scan` y `Sort`, sin utilizar el índice. Se obtuvieron 1,000 coincidencias y se descartaron 119,000 registros. Tiempo de planificación: 0.130 ms. Tiempo de ejecución: **30.674 ms**. La expresión conserva el resultado pero requiere evaluar el filtro sin usar directamente el índice de la columna.

![05-filtro-expresion](evidencias/3.3/05-filtro-expresion.png)

## 5. Costo del índice e inserción masiva

### Almacenamiento

```sql
SELECT pg_size_pretty(pg_relation_size('detalle_venta_rendimiento')) AS espacio_tabla,
       pg_size_pretty(pg_relation_size('idx_rendimiento_precio')) AS espacio_indice,
       pg_size_pretty(pg_total_relation_size('detalle_venta_rendimiento')) AS espacio_total;
```

| Elemento | Tamaño medido |
|---|---:|
| Tabla (relación principal) | 6,144 kB |
| Índice | 2,656 kB |
| Espacio total | 8,840 kB |

El índice representa 2,656 / 6,144 × 100 = **43.23%** del tamaño de la relación principal. El total incluye 40 kB adicionales de almacenamiento asociado.

![06-espacio](evidencias/3.3/06-espacio.png)

### Inserción masiva

```sql
BEGIN;
EXPLAIN ANALYZE
INSERT INTO detalle_venta_rendimiento
    (idventa, idproducto, cantidad, precio_unitario)
SELECT d.idventa + g.n * 1000, d.idproducto, d.cantidad, d.precio_unitario
FROM detalle_venta_3fn d
CROSS JOIN generate_series(10001, 11000) AS g(n);
```

Se insertaron 12,000 registros dentro de una transacción (12 × 1,000). El plan muestra un `Nested Loop` con 12,000 filas de entrada a `Insert`, con tiempo de planificación de 0.166 ms y tiempo de ejecución de **40.221 ms**. El tiempo incluye la ejecución de la inserción con mantenimiento del índice, pero no un COMMIT. No se midió una inserción equivalente sin índice, por lo que no se atribuye un sobrecosto cuantitativo aislado al índice.

![07-insercion](evidencias/3.3/07-insercion.png)

### Reversión y comprobación

```sql
ROLLBACK;
SELECT COUNT(*) AS total_registros FROM detalle_venta_rendimiento;
```

Resultado: **120,000 registros**. Se revirtió la inserción de prueba y se conservó el conteo inicial de filas visibles.

![08-rollback](evidencias/3.3/08-rollback.png)

## Conclusión

El índice B-tree sobre el precio unitario mejoró notablemente el filtro selectivo en los datos sintéticos de Boutique Style. Se observó una reducción del tiempo de ejecución de 93.00% y un cambio de recorrido secuencial a acceso por bitmap. La mejora tiene un costo de almacenamiento y mantenimiento al escribir; además, una expresión aplicada a la columna puede impedir el uso directo del índice. Las pruebas se realizaron en una tabla independiente y se conservó el conteo de 120,000 registros al finalizar.
