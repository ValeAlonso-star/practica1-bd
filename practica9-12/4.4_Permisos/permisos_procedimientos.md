# Ejercicio 4.4. Permisos sobre procedimientos — Boutique Style

Base: `boutique_2_2`. Gestor: PostgreSQL 17, en Docker, mediante psql. Fecha de las evidencias: 10 de diciembre de 2026.

## Objetivo y configuración

Se retiraron los permisos directos de escritura del rol de aplicación sobre `public.producto_3fn` y se autorizó la modificación controlada del color mediante `public.actualizar_color_producto(integer,text)`. El diagnóstico inicial mostró únicamente `postgres` entre los roles consultados, ningún procedimiento en `public` y ningún permiso de tabla para otros roles en ese esquema. Por ello se crearon `boutique_app_44` y `boutique_proc_44` como roles NOLOGIN. El segundo es propietario del procedimiento y solo recibe lectura de `idproducto` y actualización de `color_producto`, además de uso del esquema. Se retiró EXECUTE a PUBLIC y se fijó un search_path seguro. El procedimiento valida el color y la existencia del producto.

```sql
REVOKE INSERT, UPDATE, DELETE ON public.producto_3fn FROM boutique_app_44;
GRANT EXECUTE ON PROCEDURE public.actualizar_color_producto(INTEGER, TEXT) TO boutique_app_44;
```

El código completo con SECURITY DEFINER se encuentra en [la migración](migraciones/044_permisos_procedimiento.sql). Los roles son una adaptación local, no una sustitución verificada de los roles del equipo de la Práctica 4. El número de migración es propuesto y debe ajustarse a la secuencia del repositorio.

## Matriz de permisos (actualización parcial de Práctica 4)

| Objeto / permiso | boutique_app_44 antes | boutique_app_44 después | boutique_proc_44 después |
|---|---|---|---|
| producto_3fn / SELECT | Sí | Sí | Solo idproducto |
| producto_3fn / INSERT | Sí | No | No |
| producto_3fn / UPDATE | Sí | No | Solo color_producto |
| producto_3fn / DELETE | Sí | No | No |
| actualizar_color_producto / EXECUTE | No existía en la medición inicial | Sí | Sí, propietario |

Los valores observados para los cuatro permisos iniciales fueron `t,t,t,t`; después de la restricción, incluyendo EXECUTE, fueron `t,f,f,f,t`. Esta matriz complementa la matriz del equipo; no se dispuso de aquella para editarla directamente.

## Prueba positiva

```sql
BEGIN;
SET ROLE boutique_app_44;
SELECT CURRENT_USER AS rol_activo;
SELECT idproducto,nombre_producto,color_producto FROM public.producto_3fn WHERE idproducto=10;
CALL public.actualizar_color_producto(10,'Azul');
SELECT idproducto,nombre_producto,color_producto FROM public.producto_3fn WHERE idproducto=10;
RESET ROLE;
ROLLBACK;
```

Resultado real: rol `boutique_app_44`, producto 10, Blusa Satinada; color inicial Negro, color después de CALL Azul. La transacción se deshizo.

## Prueba negativa y verificación

```sql
BEGIN;
SET LOCAL ROLE boutique_app_44;
SELECT CURRENT_USER AS rol_activo;
UPDATE public.producto_3fn SET color_producto='Rojo' WHERE idproducto=10;
ROLLBACK;
SELECT CURRENT_USER AS rol_activo;
SELECT idproducto,nombre_producto,color_producto FROM public.producto_3fn WHERE idproducto=10;
```

Resultado real: `ERROR: permission denied for table producto_3fn`. Después de ROLLBACK el rol activo fue `postgres` y el color final fue Negro. Se repitió esta prueba para eliminar un error de sintaxis accidental de la primera ejecución. El rechazo por permisos es el resultado esperado.

## Conclusión

La aplicación conserva la lectura y puede modificar el color únicamente por medio de la operación autorizada. SECURITY DEFINER permite usar los privilegios limitados del dueño del procedimiento sin conceder escritura directa al rol de aplicación. Los datos de prueba quedaron restaurados. La integración con los procedimientos y roles de los demás integrantes queda pendiente de conciliación.

## Evidencias originales

### 1. Diagnostico

![01_diagnostico](evidencias/4.4/01_diagnostico.webp)

### 2. Roles

![02_roles](evidencias/4.4/02_roles.webp)

### 3. Permisos antes

![03_permisos_antes](evidencias/4.4/03_permisos_antes.webp)

### 4. Procedimiento

![04_procedimiento](evidencias/4.4/04_procedimiento.webp)

### 5. Revoke grant

![05_revoke_grant](evidencias/4.4/05_revoke_grant.webp)

### 6. Permisos despues

![06_permisos_despues](evidencias/4.4/06_permisos_despues.webp)

### 7. Call exitoso

![07_call_exitoso](evidencias/4.4/07_call_exitoso.webp)

### 8. Update rechazado rollback

![08_update_rechazado_rollback](evidencias/4.4/08_update_rechazado_rollback.webp)


**Nota de integración del ZIP:** se adaptó la migración para admitir los roles y el procedimiento ya existentes después de 4.3. No se volvió a ejecutar esta adaptación. La matriz es parcial y debe integrarse con la matriz original del equipo.
