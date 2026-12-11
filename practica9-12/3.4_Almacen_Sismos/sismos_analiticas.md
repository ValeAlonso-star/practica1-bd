# Ejercicio 3.4. El almacén asignado — Sismos

**Entorno:** PostgreSQL 17.11, base `datawarehouse`, esquema `public`, contenedor `seismic-data-visualization-system-db-1`. Ejecución real mediante psql en PowerShell, el 10 de diciembre de 2026. Las consultas son de solo lectura.

## Estructura y datos de partida

| Tabla | Registros |
|---|---:|
| fact_impacto_sismos_imputed | 196576 |
| dim_sismos | 319592 |
| dim_tiempo | 319592 |
| dim_zonas | 32 |
| dim_economia | 32 |

La tabla de hechos referencia las cuatro dimensiones mediante `id_sismo`, `id_tiempo`, `id_zonas` e `id_economia`. Los conteos corresponden a filas, no necesariamente a eventos únicos. [Estructura de hechos](evidencias/04_hechos.webp), [dimensión sísmica](evidencias/05_sismos.webp), [tiempo y zonas](evidencias/06_tiempo_zonas.webp), [economía](evidencias/07_economia.webp), [conteos](evidencias/08_conteos.webp).

## Consulta 1. Actividad sísmica en Jalisco durante 2017

**Pregunta:** ¿Cuántos sismos registrados en la tabla de hechos ocurrieron cada mes en Jalisco durante 2017 y cuál fue su magnitud promedio y máxima?

```sql
-- Consulta 1: Actividad sismica en Jalisco
SELECT t.mes,
       COUNT(DISTINCT f.id_sismo) AS total_sismos,
       ROUND(AVG(s.magnitud)::numeric, 2) AS magnitud_promedio,
       ROUND(MAX(s.magnitud)::numeric, 2) AS magnitud_maxima
FROM fact_impacto_sismos_imputed f
INNER JOIN dim_sismos s ON f.id_sismo = s.id_sismo
INNER JOIN dim_tiempo t ON f.id_tiempo = t.id_tiempo
INNER JOIN dim_zonas z ON f.id_zonas = z.id_zonas
WHERE t.anio = 2017
AND TRIM(z.nom_ent) ILIKE 'Jalisco'
GROUP BY t.mes
ORDER BY t.mes;
```

| Mes | Total de sismos | Magnitud promedio | Magnitud máxima |
|---:|---:|---:|---:|
| 1 | 40 | 3.51 | 4.10 |
| 2 | 45 | 3.66 | 4.30 |
| 3 | 57 | 3.69 | 4.50 |
| 4 | 33 | 3.51 | 4.20 |
| 5 | 62 | 3.55 | 4.60 |
| 6 | 63 | 3.59 | 4.30 |
| 7 | 58 | 3.45 | 4.30 |
| 8 | 89 | 3.46 | 4.10 |
| 9 | 56 | 3.46 | 4.30 |
| 10 | 47 | 3.60 | 4.80 |
| 11 | 58 | 3.58 | 5.60 |
| 12 | 62 | 3.54 | 4.40 |

**Resultado:** 12 filas. La suma de los conteos mensuales es 670; agosto presentó 89 y abril 33. La magnitud máxima fue 5.60 en noviembre. El conteo elimina identificadores duplicados dentro de cada mes. El promedio se calcula sobre las filas reunidas con magnitud no nula, por lo que podría ponderar repetidos si un evento tiene varias filas de hechos.

**Interpretación:** se reúnen tres dimensiones con la tabla de hechos, se filtra por zona y año y se agrupa por mes. El caso coincide temáticamente con la consulta de Jalisco en 2017 descrita en *Cuando México tiembla*; no se dispone de una cifra publicada comparable para estos mismos filtros y tabla.

![Ejecución real de la consulta 1](evidencias/01_jalisco.webp)

## Consulta 2. Sismos acumulados por año

**Pregunta:** ¿Cómo se acumula el conteo anual de sismos de magnitud igual o superior a 3.5 entre 2016 y 2025?

```sql
-- Consulta 2: Sismos acumulados por anio
WITH resumen_anual AS (
    SELECT t.anio, COUNT(DISTINCT f.id_sismo) AS total_sismos
    FROM fact_impacto_sismos_imputed f
    INNER JOIN dim_tiempo t ON f.id_tiempo = t.id_tiempo
    INNER JOIN dim_sismos s ON f.id_sismo = s.id_sismo
    WHERE t.anio BETWEEN 2016 AND 2025
    AND s.magnitud >= 3.5
    GROUP BY t.anio
)
SELECT anio, total_sismos,
       SUM(total_sismos) OVER (
           ORDER BY anio
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS sismos_acumulados
FROM resumen_anual
ORDER BY anio;
```

| Año | Total de sismos | Sismos acumulados |
|---:|---:|---:|
| 2016 | 6219 | 6219 |
| 2017 | 14184 | 20403 |
| 2018 | 15876 | 36279 |
| 2019 | 13310 | 49589 |
| 2020 | 13229 | 62818 |
| 2021 | 11484 | 74302 |
| 2022 | 10473 | 84775 |
| 2023 | 8645 | 93420 |
| 2024 | 5043 | 98463 |
| 2025 | 5 | 98468 |

**Resultado:** 10 filas. La suma de los conteos anuales es 98468; el máximo anual corresponde a 2018 con 15876. El acumulado de 2017 se comprueba sumando 6219 + 14184 = 20403. La función de ventana `SUM() OVER()` conserva las filas anuales y añade el acumulado. La unicidad global de los identificadores entre años no se comprobó independientemente.

**Comparación con el manuscrito R3:** la sección 2.1 (p. 3) reporta 170880 registros del SSN y 3945 de ComCat para la selección de México en 2016–2025, con magnitud reportada ≥ 3.5 y límites de latitud [14,33] y longitud [-118,-86], incluyendo áreas marítimas y vecinas. Frente al conteo SSN, la diferencia aritmética es 170880 − 98468 = 72412 (42.38 % menos). La consulta local parte de la tabla de hechos, no del catálogo SSN completo, y no aplica explícitamente el rectángulo geográfico ni selecciona una fuente de catálogo. No se verificó igualdad de cobertura ni versión de datos. Los cinco registros de 2025 sugieren revisar la cobertura temporal y no permiten concluir que la actividad real haya disminuido a cinco eventos. La causa exacta de la diferencia no está comprobada.

![Ejecución real de la consulta 2](evidencias/02_acumulado.webp)

## Consulta 3. Clasificación de impacto económico por estado

**Pregunta:** ¿Cuáles son los diez primeros lugares de los estados según el promedio del indicador de impacto económico registrado?

```sql
-- Consulta 3: Clasificacion de impacto economico
WITH impacto_estatal AS (
    SELECT z.nom_ent AS estado,
           COUNT(DISTINCT f.id_sismo) AS total_sismos,
           AVG(f.impacto_economico) AS impacto_promedio
    FROM fact_impacto_sismos_imputed f
    INNER JOIN dim_zonas z ON f.id_zonas = z.id_zonas
    WHERE f.impacto_economico IS NOT NULL
    AND z.nom_ent IS NOT NULL
    GROUP BY z.entidad, z.nom_ent
),
clasificacion AS (
    SELECT estado, total_sismos,
           ROUND(impacto_promedio::numeric, 2) AS impacto_economico_promedio,
           DENSE_RANK() OVER (ORDER BY impacto_promedio DESC) AS posicion
    FROM impacto_estatal
)
SELECT *
FROM clasificacion
WHERE posicion <= 10
ORDER BY posicion, estado;
```

| Estado | Total de sismos | Impacto económico promedio | Posición |
|---|---:|---:|---:|
| Jalisco | 11101 | 10854723.37 | 1 |
| Guanajuato | 110 | 8969536.94 | 2 |
| Puebla | 1443 | 5256714.70 | 3 |
| Sonora | 2651 | 4086788.04 | 4 |
| Hidalgo | 824 | 2573586.18 | 5 |
| Aguascalientes | 46 | 2409748.96 | 6 |
| Sinaloa | 1325 | 2229810.66 | 7 |
| Morelos | 290 | 1836204.51 | 8 |
| Durango | 82 | 1388069.10 | 9 |
| Oaxaca | 112905 | 1333011.04 | 10 |

**Resultado:** 10 filas. Jalisco ocupa la primera posición con 10854723.37; Oaxaca aparece en décimo lugar pese a tener 112905 identificadores sísmicos distintos entre los registros seleccionados. Se excluyen impactos nulos. El promedio se calcula por fila de hechos, no por evento único, y `DENSE_RANK()` conserva empates según el valor sin redondear. La lista obtenida está ordenada de mayor a menor indicador.

**Comparación:** el artículo *Cuando México tiembla* describe la integración de datos sísmicos, población y economía; el R3 se enfoca en asociaciones y familias sísmicas. Este ranking complementa dichos análisis, pero no reproduce una clasificación económica publicada. No se verificaron la fórmula de imputación, unidad ni equivalencia del indicador con pérdidas observadas; tampoco se contrastó un ranking del tablero. No debe interpretarse como una estimación monetaria validada.

![Ejecución real de la consulta 3](evidencias/03_clasificacion.webp)

## Conclusión

Las tres consultas se ejecutaron correctamente sobre el almacén original. Se aplicaron agrupaciones por tiempo y zona, reuniones, agregaciones y dos funciones de ventana (`SUM` y `DENSE_RANK`). Se obtuvieron resultados verificables en las capturas y se identificaron diferencias de alcance frente al manuscrito. Para atribuir esas diferencias a una causa específica sería necesario igualar la fuente, versión, filtros geográficos, cobertura temporal y granularidad de los datos.

## Referencias

- Villa Vargas, J. M., & Hurtado Avilés, G. (2026). *A browser-based seismic data observatory for detecting and comparing earthquake sequences across North American catalogues* (manuscrito R3), sección 2.1, p. 3. https://github.com/gabrielhuav/Seismic_Data_Geosciences/blob/main/paper/manuscript/out/Seismic_CG_manuscript_R3.pdf
- Villa Vargas, J. M., Hurtado Avilés, G., & Climent Hernández, J. A. (2026). Cuando México tiembla: la historia contada por los datos. *AZCATL Revista de Divulgación en Ciencias, Ingeniería e Innovación, 4*(6), 28–33. https://doi.org/10.24275/AZC2026E1004. Referencia temática a partir del resumen previo del equipo.
