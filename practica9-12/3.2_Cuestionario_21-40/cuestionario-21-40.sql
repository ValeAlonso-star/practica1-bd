-- Ejercicio 3.2 | universidad_avanzada | PostgreSQL | revisión 2027-1
-- Ejecutar después de cargar DDL y DML revisados.

-- Pregunta 21: Lista el nombre completo de todos los profesores con su departamento
SELECT CONCAT(p.nombre, ' ', p.apellido) AS nombre_completo,
       d.nombre AS departamento
FROM profesores p
LEFT JOIN departamentos d ON p.id_departamento = d.id_departamento
ORDER BY nombre_completo;

-- Pregunta 22: ¿Cuántos estudiantes están inscritos en asignaturas del departamento 'Ciencias de la Computación'?
SELECT COUNT(DISTINCT i.matricula_estudiante) AS total_estudiantes
FROM inscripciones i
JOIN grupos g ON i.id_grupo = g.id_grupo
JOIN asignaturas a ON g.codigo_asignatura = a.codigo
JOIN departamentos d ON a.id_departamento = d.id_departamento
WHERE d.nombre = 'Ciencias de la Computación';

-- Pregunta 23: Muestra todas las asignaturas con sus prerequisitos (nombre de ambas)
SELECT a.nombre AS asignatura, b.nombre AS prerequisito
FROM prerequisitos p
JOIN asignaturas a ON p.asignatura = a.codigo
JOIN asignaturas b ON p.prerequisito = b.codigo
ORDER BY a.nombre;

-- Pregunta 24: ¿Cuántos profesores de categoría 'TIT' imparten grupos en semestre 2024-1?
SELECT COUNT(DISTINCT p.dni) AS total_profesores
FROM profesores p
JOIN grupos g ON p.dni = g.dni_profesor
WHERE p.categoria = 'TIT' AND g.semestre = '2024-1';

-- Pregunta 25: ¿Cuántos estudiantes tienen como tutor a un profesor del departamento 'Matemáticas'?
SELECT COUNT(*) AS total_estudiantes
FROM estudiantes e
JOIN profesores p ON e.tutor_dni = p.dni
JOIN departamentos d ON p.id_departamento = d.id_departamento
WHERE d.nombre = 'Matemáticas';

-- Pregunta 26: ¿Cuál es el nombre del profesor con el salario más alto?
SELECT CONCAT(nombre, ' ', apellido) AS nombre_completo, salario
FROM profesores
WHERE salario = (SELECT MAX(salario) FROM profesores);

-- Pregunta 27: ¿Cuántos profesores ganan más que el salario promedio?
SELECT COUNT(*) AS total_profesores
FROM profesores
WHERE salario > (SELECT AVG(salario) FROM profesores);

-- Pregunta 28: ¿Cuál es el nombre del estudiante con el promedio más alto?
SELECT CONCAT(nombre, ' ', apellido) AS nombre_completo, promedio
FROM estudiantes
WHERE promedio = (SELECT MAX(promedio) FROM estudiantes);

-- Pregunta 29: ¿Cuántas asignaturas tienen más créditos totales (teoría+práctica) que el promedio?
SELECT COUNT(*) AS total_asignaturas
FROM asignaturas
WHERE (creditos_teoria + creditos_practica) >
(SELECT AVG(creditos_teoria + creditos_practica) FROM asignaturas);

-- Pregunta 30: ¿Qué departamento tiene el mayor presupuesto? (nombre)
SELECT nombre, presupuesto
FROM departamentos
WHERE presupuesto = (
    SELECT MAX(presupuesto)
    FROM departamentos
);

-- Pregunta 31: ¿Qué departamento tiene más profesores? (nombre y cantidad)
WITH profesores_departamento AS (
    SELECT d.nombre AS departamento,
           COUNT(p.dni) AS cantidad
    FROM departamentos d
    LEFT JOIN profesores p
    ON d.id_departamento = p.id_departamento
    GROUP BY d.id_departamento, d.nombre
)
SELECT departamento, cantidad
FROM profesores_departamento
WHERE cantidad = (
    SELECT MAX(cantidad)
    FROM profesores_departamento
);

-- Pregunta 32: ¿Qué profesor imparte más grupos en semestre 2024-1? (nombre completo)
WITH grupos_profesor AS (
    SELECT p.dni,
           CONCAT(p.nombre, ' ', p.apellido)
           AS nombre_completo,
           COUNT(*) AS total_grupos
    FROM profesores p
    INNER JOIN grupos g
    ON p.dni = g.dni_profesor
    WHERE g.semestre = '2024-1'
    GROUP BY p.dni, p.nombre, p.apellido
)
SELECT nombre_completo, total_grupos
FROM grupos_profesor
WHERE total_grupos = (
    SELECT MAX(total_grupos)
    FROM grupos_profesor
);

-- Pregunta 33: ¿Cuántos estudiantes tiene cada tutor? (solo tutores con más de 2 estudiantes)
SELECT CONCAT(p.nombre, ' ', p.apellido)
       AS nombre_tutor,
       COUNT(e.matricula) AS total_estudiantes
FROM profesores p
INNER JOIN estudiantes e
ON p.dni = e.tutor_dni
GROUP BY p.dni, p.nombre, p.apellido
HAVING COUNT(e.matricula) > 2
ORDER BY total_estudiantes DESC;

-- Pregunta 34: ¿Cuál es el promedio de calificaciones finales de estudiantes aprobados?
SELECT ROUND(AVG(calificacion_final), 2)
       AS promedio_aprobados
FROM inscripciones
WHERE estado = 'Aprobado';

-- Pregunta 35: ¿Cuántas asignaturas hay por cada nivel? (Básico, Intermedio, Avanzado, Especialización)
SELECT nivel,
       COUNT(*) AS total_asignaturas
FROM asignaturas
GROUP BY nivel
ORDER BY total_asignaturas DESC;

-- Pregunta 36: ¿Cuántos grupos están al límite o sobrecupo (inscritos >= cupo)?
SELECT COUNT(*) AS grupos_limite_sobrecupo
FROM grupos
WHERE inscritos >= cupo;

-- Pregunta 37: ¿Cuántas asignaturas NO tienen prerequisitos?
SELECT COUNT(*) AS asignaturas_sin_prerequisitos
FROM asignaturas a
WHERE NOT EXISTS (
    SELECT 1
    FROM prerequisitos p
    WHERE p.asignatura = a.codigo
);

-- Pregunta 38: ¿Cuántos profesores NO imparten grupos en el semestre 2024-1?
SELECT COUNT(*) AS profesores_sin_grupos
FROM profesores p
WHERE NOT EXISTS (
    SELECT 1
    FROM grupos g
    WHERE g.dni_profesor = p.dni
    AND g.semestre = '2024-1'
);

-- Pregunta 39: ¿Cuántos estudiantes tienen promedio superior al promedio general?
SELECT COUNT(*) AS estudiantes_sobre_promedio
FROM estudiantes
WHERE promedio > (
    SELECT AVG(promedio)
    FROM estudiantes
);

-- Pregunta 40: ¿Cuál es la asignatura más popular (más inscripciones) en semestre 2024-1?
WITH popularidad AS (
    SELECT a.codigo,
           a.nombre AS asignatura,
           COUNT(i.id_inscripcion) AS total_inscripciones
    FROM asignaturas a
    INNER JOIN grupos g
    ON a.codigo = g.codigo_asignatura
    INNER JOIN inscripciones i
    ON g.id_grupo = i.id_grupo
    WHERE g.semestre = '2024-1'
    GROUP BY a.codigo, a.nombre
)
SELECT asignatura, total_inscripciones
FROM popularidad
WHERE total_inscripciones = (
    SELECT MAX(total_inscripciones)
    FROM popularidad
);
