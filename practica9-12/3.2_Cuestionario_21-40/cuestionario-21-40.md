# Ejercicio 3.2 — Cuestionario 21–40

Base de datos: `universidad_avanzada`. PostgreSQL, revisión 2027-1.

Preguntas 21–29: resultados y evidencias recuperados de la Práctica 5.1. Preguntas 30–40: ejecución en Utils+ el 10 de diciembre de 2026, con las siete tablas pertinentes cargadas desde el DML revisado. Las demás tablas no intervienen en estas consultas.

Código: [cuestionario-21-40.sql](cuestionario-21-40.sql).

## 21. Lista el nombre completo de todos los profesores con su departamento

**Resultado:** 15 profesores con su departamento correspondiente.

**Filas devueltas:** 15.

**Explicación:** LEFT JOIN relaciona profesores con departamentos e incluye a todos los profesores. La lista completa se muestra a continuación.

| Nombre completo | Departamento |
|---|---|
| Ana García Martínez | Ciencias de la Computación |
| Carlos Ruiz Sánchez | Ingeniería de Software |
| Carmen Vega Ramírez | Inteligencia Artificial |
| Diego Flores Núñez | Matemáticas |
| Elena Jiménez Ortiz | Redes y Telecomunicaciones |
| Fernando Castro Mora | Seguridad Informática |
| Isabel Ramos Vargas | Seguridad Informática |
| Jorge Martín Díaz | Sistemas de Información |
| Laura Gómez Torres | Ingeniería de Software |
| Luis Pérez Rodríguez | Ciencias de la Computación |
| María López Fernández | Matemáticas |
| Miguel Torres Castillo | Redes y Telecomunicaciones |
| Patricia Hernández Cruz | Inteligencia Artificial |
| Roberto Silva Moreno | Ciencias de la Computación |
| Sofía Mendoza Cruz | Sistemas de Información |

[Evidencia de ejecución](evidencias/3.2/pregunta-21.png)

## 22. ¿Cuántos estudiantes están inscritos en asignaturas del departamento 'Ciencias de la Computación'?

**Resultado:** 7 estudiantes.

**Filas devueltas:** 1.

**Explicación:** JOIN relaciona inscripciones, grupos, asignaturas y departamentos. COUNT(DISTINCT) evita contar dos veces al mismo estudiante.

[Evidencia de ejecución](evidencias/3.2/pregunta-22.png)

## 23. Muestra todas las asignaturas con sus prerequisitos (nombre de ambas)

**Resultado:** 19 relaciones entre asignaturas y sus prerrequisitos.

**Filas devueltas:** 19.

**Explicación:** Dos JOIN sobre asignaturas recuperan el nombre de cada materia y su prerrequisito. La consulta ejecutada muestra las relaciones existentes, no las asignaturas sin prerrequisitos.

| Asignatura | Prerrequisito |
|---|---|
| Álgebra Lineal | Cálculo II |
| Algoritmos Avanzados | Estructuras de Datos |
| Aprendizaje Automático | Inteligencia Artificial |
| Aprendizaje Automático | Matemáticas Discretas |
| Arquitectura de Software | Ingeniería de Software II |
| Bases de Datos | Estructuras de Datos |
| Business Intelligence | Sistemas de Información |
| Business Intelligence | Bases de Datos |
| Cálculo II | Cálculo I |
| Criptografía | Fundamentos de Seguridad |
| Criptografía | Matemáticas Discretas |
| Deep Learning | Aprendizaje Automático |
| Estructuras de Datos | Introducción a la Programación |
| Ethical Hacking | Criptografía |
| Ingeniería de Software II | Ingeniería de Software I |
| Inteligencia Artificial | Algoritmos Avanzados |
| Inteligencia Artificial | Álgebra Lineal |
| Matemáticas Discretas | Álgebra Lineal |
| Redes Avanzadas | Redes de Computadoras |

[Evidencia de ejecución](evidencias/3.2/pregunta-23.png)

## 24. ¿Cuántos profesores de categoría 'TIT' imparten grupos en semestre 2024-1?

**Resultado:** 6 profesores de categoría TIT.

**Filas devueltas:** 1.

**Explicación:** JOIN relaciona profesores y grupos; COUNT(DISTINCT) cuenta profesores únicos del semestre 2024-1.

[Evidencia de ejecución](evidencias/3.2/pregunta-24.png)

## 25. ¿Cuántos estudiantes tienen como tutor a un profesor del departamento 'Matemáticas'?

**Resultado:** 2 estudiantes.

**Filas devueltas:** 1.

**Explicación:** Se relacionan estudiantes, profesores y departamentos y se filtran los tutores del departamento de Matemáticas.

[Evidencia de ejecución](evidencias/3.2/pregunta-25.png)

## 26. ¿Cuál es el nombre del profesor con el salario más alto?

**Resultado:** Patricia Hernández Cruz, con un salario de 60,000.00.

**Filas devueltas:** 1.

**Explicación:** MAX(salario) obtiene el mayor salario y la consulta recupera el nombre de la profesora correspondiente.

[Evidencia de ejecución](evidencias/3.2/pregunta-26.png)

## 27. ¿Cuántos profesores ganan más que el salario promedio?

**Resultado:** 6 profesores.

**Filas devueltas:** 1.

**Explicación:** AVG(salario) calcula el salario promedio y COUNT(*) cuenta a los profesores que lo superan.

[Evidencia de ejecución](evidencias/3.2/pregunta-27.png)

## 28. ¿Cuál es el nombre del estudiante con el promedio más alto?

**Resultado:** Carmen Flores Vega, con un promedio de 9.50.

**Filas devueltas:** 1.

**Explicación:** MAX(promedio) identifica el promedio más alto y la consulta recupera el nombre de la estudiante.

[Evidencia de ejecución](evidencias/3.2/pregunta-28.png)

## 29. ¿Cuántas asignaturas tienen más créditos totales (teoría+práctica) que el promedio?

**Resultado:** 6 asignaturas.

**Filas devueltas:** 1.

**Explicación:** Se suman los créditos de teoría y práctica, se calcula su promedio con AVG y se cuentan las asignaturas que lo superan.

[Evidencia de ejecución](evidencias/3.2/pregunta-29.png)

## 30. ¿Qué departamento tiene el mayor presupuesto? (nombre)

**Resultado:** Inteligencia Artificial, con un presupuesto de 600,000.00.

**Filas devueltas:** 1.

**Explicación:** MAX obtiene el mayor presupuesto; la igualdad devuelve todos los departamentos empatados.

[Evidencia de ejecución](evidencias/3.2/pregunta-30.png)

## 31. ¿Qué departamento tiene más profesores? (nombre y cantidad)

**Resultado:** Ciencias de la Computación, con 3 profesores.

**Filas devueltas:** 1.

**Explicación:** LEFT JOIN conserva los departamentos; COUNT cuenta sus profesores y MAX identifica la cantidad mayor, incluidos empates.

[Evidencia de ejecución](evidencias/3.2/pregunta-31.png)

## 32. ¿Qué profesor imparte más grupos en semestre 2024-1? (nombre completo)

**Resultado:** Ana García Martínez, con 4 grupos.

**Filas devueltas:** 1.

**Explicación:** Se cuentan los grupos por profesor en el semestre indicado y se recuperan todos los que alcanzan el máximo.

[Evidencia de ejecución](evidencias/3.2/pregunta-32.png)

## 33. ¿Cuántos estudiantes tiene cada tutor? (solo tutores con más de 2 estudiantes)

**Resultado:** Ana García Martínez, con 3 estudiantes.

**Filas devueltas:** 1.

**Explicación:** Se agrupan los estudiantes por tutor y HAVING conserva los grupos con más de dos estudiantes.

[Evidencia de ejecución](evidencias/3.2/pregunta-33.png)

## 34. ¿Cuál es el promedio de calificaciones finales de estudiantes aprobados?

**Resultado:** 8.88.

**Filas devueltas:** 1.

**Explicación:** Se filtran las inscripciones aprobadas y se calcula el promedio de calificaciones finales, redondeado a dos decimales.

[Evidencia de ejecución](evidencias/3.2/pregunta-34.png)

## 35. ¿Cuántas asignaturas hay por cada nivel? (Básico, Intermedio, Avanzado, Especialización)

**Resultado:** Básico: 4; Intermedio: 8; Avanzado: 7; Especialización: 2.

**Filas devueltas:** 4.

**Explicación:** GROUP BY agrupa por nivel y COUNT cuenta las asignaturas. La suma es 21.

[Evidencia de ejecución](evidencias/3.2/pregunta-35.png)

## 36. ¿Cuántos grupos están al límite o sobrecupo (inscritos >= cupo)?

**Resultado:** 2 grupos: CS101-B (40/40) y MA101-B (46/45).

**Filas devueltas:** 1.

**Explicación:** Se compara directamente grupos.inscritos, la cifra oficial de control escolar, con el cupo. No se cuentan filas de inscripciones.

[Evidencia de ejecución](evidencias/3.2/pregunta-36.png)

## 37. ¿Cuántas asignaturas NO tienen prerequisitos?

**Resultado:** 6 asignaturas.

**Filas devueltas:** 1.

**Explicación:** NOT EXISTS identifica asignaturas que no tienen registros de prerrequisitos.

[Evidencia de ejecución](evidencias/3.2/pregunta-37.png)

## 38. ¿Cuántos profesores NO imparten grupos en el semestre 2024-1?

**Resultado:** 1 profesor: Roberto Silva Moreno.

**Filas devueltas:** 1.

**Explicación:** NOT EXISTS identifica profesores sin grupos asignados en el semestre indicado.

[Evidencia de ejecución](evidencias/3.2/pregunta-38.png)

## 39. ¿Cuántos estudiantes tienen promedio superior al promedio general?

**Resultado:** 8 estudiantes.

**Filas devueltas:** 1.

**Explicación:** AVG obtiene el promedio general y COUNT cuenta los estudiantes que lo superan.

[Evidencia de ejecución](evidencias/3.2/pregunta-39.png)

## 40. ¿Cuál es la asignatura más popular (más inscripciones) en semestre 2024-1?

**Resultado:** Estructuras de Datos, con 3 inscripciones.

**Filas devueltas:** 1.

**Explicación:** Se cuentan las filas de inscripciones por asignatura en el semestre indicado. MAX conserva todos los empates. No se utiliza el total oficial de inscritos de los grupos.

[Evidencia de ejecución](evidencias/3.2/pregunta-40.png)

