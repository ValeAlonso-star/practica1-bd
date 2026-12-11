-- Reconstruccion; ejecutar sobre una copia de universidad_avanzada.
BEGIN;
UPDATE public.grupos g SET inscritos=(SELECT COUNT(*) FROM public.inscripciones i WHERE i.id_grupo=g.id_grupo);
CREATE OR REPLACE FUNCTION public.actualizar_inscritos() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP IN ('UPDATE','DELETE') THEN
        UPDATE public.grupos SET inscritos=(SELECT COUNT(*) FROM public.inscripciones i WHERE i.id_grupo=OLD.id_grupo)
        WHERE id_grupo=OLD.id_grupo;
    END IF;
    IF TG_OP IN ('UPDATE','INSERT') THEN
        UPDATE public.grupos SET inscritos=(SELECT COUNT(*) FROM public.inscripciones i WHERE i.id_grupo=NEW.id_grupo)
        WHERE id_grupo=NEW.id_grupo;
    END IF;
    RETURN NULL;
END;
$$;
DROP TRIGGER IF EXISTS trg_actualizar_inscritos ON public.inscripciones;
CREATE TRIGGER trg_actualizar_inscritos AFTER INSERT OR UPDATE OR DELETE ON public.inscripciones
FOR EACH ROW EXECUTE FUNCTION public.actualizar_inscritos();
DO $$
DECLARE
    alumno varchar(12); grupo_a integer; grupo_b integer; nueva integer;
    descuadrados bigint; paso text;
BEGIN
    SELECT e.matricula,g1.id_grupo,g2.id_grupo INTO alumno,grupo_a,grupo_b
    FROM public.estudiantes e CROSS JOIN public.grupos g1 CROSS JOIN public.grupos g2
    WHERE g1.id_grupo<>g2.id_grupo AND NOT EXISTS (
        SELECT 1 FROM public.inscripciones i WHERE i.matricula_estudiante=e.matricula
        AND i.id_grupo IN (g1.id_grupo,g2.id_grupo))
    ORDER BY e.matricula,g1.id_grupo,g2.id_grupo LIMIT 1;
    IF alumno IS NULL THEN RAISE EXCEPTION 'Faltan datos para probar alta y cambio'; END IF;
    SELECT COALESCE(MAX(id_inscripcion),0)+1 INTO nueva FROM public.inscripciones;
    FOREACH paso IN ARRAY ARRAY['Inicial','Alta','Cambio de grupo','Baja','Preparar cascada','Borrado en cascada'] LOOP
        CASE paso
        WHEN 'Alta' THEN
            INSERT INTO public.inscripciones (id_inscripcion,matricula_estudiante,id_grupo,fecha_inscripcion)
            VALUES (nueva,alumno,grupo_a,CURRENT_DATE);
        WHEN 'Cambio de grupo' THEN
            UPDATE public.inscripciones SET id_grupo=grupo_b WHERE id_inscripcion=nueva;
        WHEN 'Baja' THEN
            DELETE FROM public.inscripciones WHERE id_inscripcion=nueva;
        WHEN 'Preparar cascada' THEN
            INSERT INTO public.inscripciones (id_inscripcion,matricula_estudiante,id_grupo,fecha_inscripcion)
            VALUES (nueva,alumno,grupo_a,CURRENT_DATE);
        WHEN 'Borrado en cascada' THEN
            DELETE FROM public.estudiantes WHERE matricula=alumno;
            IF EXISTS (SELECT 1 FROM public.inscripciones WHERE matricula_estudiante=alumno) THEN
                RAISE EXCEPTION 'FALLO: cascada';
            END IF;
        ELSE NULL;
        END CASE;
        SELECT COUNT(*) INTO descuadrados FROM public.grupos g
        WHERE g.inscritos IS DISTINCT FROM (SELECT COUNT(*) FROM public.inscripciones i WHERE i.id_grupo=g.id_grupo);
        IF descuadrados<>0 THEN RAISE EXCEPTION 'FALLO: % - % grupos descuadrados',paso,descuadrados; END IF;
        RAISE NOTICE 'OK: % - % grupos descuadrados',paso,descuadrados;
    END LOOP;
END;
$$;
ROLLBACK;
SELECT 'Pruebas 4.1 superadas' AS resultado;
