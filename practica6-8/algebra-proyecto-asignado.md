# Ejercicio 2.3. Álgebra del proyecto asignado

Proyecto asignado de visualización de datos sísmicos de México.

Integrantes:
Irvin Martinez Gonzalez.
Alonso Peña Valeria Elide
Perez Mateos Evelyn Yamilet

## Consulta 1. Zonas con más de 50,000 habitantes

### Pregunta

¿Qué zonas tienen más de 50,000 habitantes y cuál es su población?

### Origen en el sistema

La consulta aparece en src/sismo.php, en el bloque llamado
"Consulta para zonas pobladas".

[Ver consulta original](https://github.com/ValeAlonso-star/Seismic-Data-Visualization-System/blob/main/src/sismo.php#L86-L92)

### SQL original

```sql
SELECT pobtot, nom_ent
FROM dim_zonas
WHERE pobtot > 50000;
```

### Álgebra relacional

```text
π pobtot, nom_ent (σ pobtot > 50000 (dim_zonas))
```

### Árbol de operadores

```mermaid
flowchart TD
    P["π pobtot, nom_ent"] --> S["σ pobtot > 50000"]
    S --> Z["dim_zonas"]
```

### Explicación

El árbol se lee de abajo hacia arriba. Se parte de dim_zonas.
La selección conserva las filas cuya población supera los
50,000 habitantes. Después, la proyección muestra únicamente
la población y el nombre de cada zona.

### Operador principal

La selección σ realiza el filtrado que responde la pregunta.
La proyección π determina las columnas que se muestran.

## Consulta 2. Producción bruta total por entidad

### Pregunta

¿Cuál es la producción bruta total de cada entidad que tiene
un nombre registrado?

### Origen en el sistema

La consulta aparece en src/aeconomica.php, en el bloque que
obtiene la producción bruta total por entidad.

[Ver consulta original](https://github.com/ValeAlonso-star/Seismic-Data-Visualization-System/blob/main/src/aeconomica.php#L59-L64)

### SQL original

```sql
SELECT
    nombre_entidad,
    SUM(produccion_bruta_total) AS total_produccion
FROM dim_economia
WHERE nombre_entidad IS NOT NULL
GROUP BY nombre_entidad
ORDER BY nombre_entidad;
```

### Álgebra relacional extendida

```text
ConNombre = σ nombre_entidad IS NOT NULL (dim_economia)
Totales = γ nombre_entidad; SUM(produccion_bruta_total) → total_produccion (ConNombre)
τ nombre_entidad (Totales)
```

### Árbol de operadores

```mermaid
flowchart TD
    O["τ nombre_entidad"] --> G["γ nombre_entidad; SUM de produccion_bruta_total"]
    G --> S["σ nombre_entidad IS NOT NULL"]
    S --> E["dim_economia"]
```

### Explicación

Se parte de dim_economia. La selección conserva los registros
que tienen nombre de entidad. Después se forma un grupo por
nombre_entidad y se suma la producción bruta de sus registros.
Finalmente, τ ordena el resultado por nombre de entidad,
reproduciendo el ORDER BY del SQL.

### Operador principal

La agrupación con agregación γ realiza el resumen solicitado.
Forma los grupos y calcula SUM(produccion_bruta_total).

## Consulta 3. Población afectada acumulada por entidad

### Pregunta

¿Cuánta población afectada acumulan los registros de impacto
sísmico por entidad?

### Origen en el sistema

La consulta aparece en src/datos_sismicos.php, dentro de la
función getPopulationData.

[Ver consulta original](https://github.com/ValeAlonso-star/Seismic-Data-Visualization-System/blob/main/src/datos_sismicos.php#L260-L271)

### SQL original

```sql
SELECT
    z.nom_ent,
    SUM(f.poblacion_afectada) AS poblacion_riesgo
FROM fact_impacto_sismos_imputed AS f
JOIN dim_zonas AS z
    ON f.id_zonas = z.id_zonas
GROUP BY z.nom_ent;
```

### Álgebra relacional

```text
F = ρ F (fact_impacto_sismos_imputed)
Z = ρ Z (dim_zonas)
Impactos = F ⋈ F.id_zonas = Z.id_zonas Z
γ nom_ent; SUM(poblacion_afectada) → poblacion_riesgo (Impactos)
```

### Árbol de operadores

```mermaid
flowchart TD
    G["γ nom_ent; SUM de poblacion_afectada"] --> J["⋈ F.id_zonas = Z.id_zonas"]
    J --> F["ρ F"]
    J --> Z["ρ Z"]
    F --> H["fact_impacto_sismos_imputed"]
    Z --> D["dim_zonas"]
```

### Explicación

Los renombramientos asignan los alias F y Z. La reunión
relaciona cada registro de impacto con su zona mediante
id_zonas. Una vez disponible el nombre de la entidad,
la agrupación suma poblacion_afectada por nom_ent.

La suma acumula los valores registrados por evento.
Una persona puede estar representada en varios eventos.

### Operador principal

La reunión ⋈ conecta los registros de impacto con la dimensión
de zonas. La agrupación γ calcula el total por entidad.
Estos dos operadores realizan el procesamiento central
de la consulta.
