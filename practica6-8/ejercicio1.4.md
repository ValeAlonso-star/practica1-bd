## Ejercicio 1.4 — El almacén asignado, frente a las formas normales

### Forma normal de las dimensiones y dependencias transitivas conservadas

En el almacén dimensional del proyecto asignado de **sismos** (como `dim_sismos` y sus dimensiones asociadas), el diseño es intencionalmente desnormalizado para fines analíticos:

* **Forma normal de las dimensiones (`dim_sismos` y demás dimensiones):** Se encuentran en **1FN** (atributos atómicos) y **2FN** (los atributos descriptivos dependen de la llave de la dimensión), pero **no cumplen 3FN** (ni **BCNF**) porque agrupan jerarquías o atributos descriptivos que dependen transitivamente de otros atributos no clave dentro de la misma dimensión.
* **Dependencia transitiva conservada:** Por ejemplo, si dentro de la dimensión de sismos o ubicación se conservan atributos como estación, localidad, estado/entidad, región sísmica o país (o jerarquías temporales a partir de la fecha/evento), se mantienen cadenas de dependencias funcionales del tipo `estacion_o_localidad -> estado_o_region -> pais` o `fecha -> mes -> trimestre -> anio`, donde atributos no clave determinan a otros atributos no clave sin ser clave candidata de la dimensión.

### Qué gana el almacén al conservar la desnormalización

* **Consultas más directas y rápidas:** Permite filtrar y agrupar sismos por región, estado, rango de magnitud, profundidad o periodo sin tener que hacer múltiples `JOIN` contra tablas normalizadas de catálogo o jerarquía.
* **Simplificación analítica:** Reduce la complejidad de las consultas de exploración y agregación sobre el almacén, favoreciendo el rendimiento de lectura en análisis dimensional.

### Cuándo conviene desnormalizar y qué vigilar en el proyecto propio

Conviene desnormalizar en un almacén o modelo analítico cuando el trabajo principal es la consulta y agregación de grandes volúmenes de datos (lectura intensiva y reportes), cuando encadenar múltiples `JOIN` encarece las consultas y cuando los datos históricos o descriptivos se consultan juntos con frecuencia; en cambio, no conviene en sistemas transaccionales (OLTP) con muchas inserciones o actualizaciones puntuales donde se prioriza evitar redundancia y anomalías. Si aplico la desnormalización en mi proyecto propio (**Boutique Style**), tendría que vigilar la **consistencia de los datos** al cargar o actualizar información (por ejemplo, que un mismo producto o cliente no tenga nombres, categorías, colores o correos distintos en distintos registros), el **impacto en escritura y mantenimiento** al actualizar datos repetidos y el **crecimiento de almacenamiento** a medida que aumentan los registros.
