# Disparadores — Práctica 9–12

## Ejercicio 4.1. El dato derivado de la Práctica 5.1

Las pruebas se realizaron sobre la base de datos `universidad_avanzada_copia` (copia de `universidad_avanzada`) en **PostgreSQL 18** mediante pgAdmin 4, respetando las columnas obligatorias, llaves foráneas y restricciones de verificación de las tablas reales (`departamentos`, `asignaturas`, `grupos`, `estudiantes` e `inscripciones`)[cite: 1, 2, 11, 12, 18].

### 1. Preparación de datos base y recálculo inicial (`Paso 0`)

Antes de ejecutar las operaciones de prueba, se aseguró la existencia del departamento, la asignatura con nivel válido según `chk_asig_nivel` (`'Básico'`), los grupos de prueba y el estudiante de prueba, y se recalculó `grupos.inscritos` con el conteo real de filas en `inscripciones` para partir de un estado coherente[cite: 1, 2, 5, 6, 8, 12, 18].

```sql
-- 0. Departamento base
INSERT INTO departamentos (id_departamento, nombre)
VALUES (1, 'Ciencias de la Computación')
ON CONFLICT DO NOTHING;

-- 1. Asignatura base con nivel válido para chk_asig_nivel
INSERT INTO asignaturas (codigo, nombre, creditos_teoria, creditos_practica, nivel, id_departamento, cupo_maximo, activa)
VALUES ('BD-01', 'Bases de Datos', 4, 2, 'Básico', 1, 30, true)
ON CONFLICT DO NOTHING;

-- 2. Dos grupos de prueba
INSERT INTO grupos (id_grupo, codigo_asignatura, numero_grupo, semestre, inscritos)
VALUES (1, 'BD-01', '101', '2026-2', 0),
       (2, 'BD-01', '102', '2026-2', 0)
ON CONFLICT DO NOTHING;

-- 3. Estudiante de prueba
INSERT INTO estudiantes (matricula, nombre, apellido, fecha_nacimiento, email, fecha_ingreso)
VALUES ('2026000001', 'Ana', 'López', '2004-05-15', 'ana.lopez@example.com', '2025-08-01')
ON CONFLICT DO NOTHING;

-- 4. Paso 0: Recalcular grupos.inscritos con el conteo real
UPDATE grupos AS g
SET inscritos = (
    SELECT COUNT(*)
    FROM inscripciones AS i
    WHERE i.id_grupo = g.id_grupo
);
