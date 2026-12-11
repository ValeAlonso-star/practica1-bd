-- Ejercicio 3.4. Ejecutar en datawarehouse (PostgreSQL 17).
-- Consultas de solo lectura.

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
