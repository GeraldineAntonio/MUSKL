-- Distribute Melanie's recorded exercise demos across up to six training days.
-- This only updates the dedicated demo routine in her trainer library.
DO $migration$
DECLARE
  v_trainer_id uuid;
  v_routine_id uuid;
  v_phase_id uuid;
  v_video_count integer;
  v_days integer;
  v_inserted_count integer;
BEGIN
  SELECT id INTO v_trainer_id
  FROM users
  WHERE role = 'trainer'
    AND status = 'active'
    AND lower(first_name) = 'melanie'
    AND lower(last_name) = 'oc'
  ORDER BY created_at
  LIMIT 1;

  IF v_trainer_id IS NULL THEN
    RAISE NOTICE 'Se omite la rutina demo: no se encontró Melanie Oc activa.';
    RETURN;
  END IF;

  SELECT id INTO v_routine_id
  FROM routines
  WHERE trainer_id = v_trainer_id
    AND name = 'DEMO · Ejercicios con video'
    AND active
  ORDER BY created_at
  LIMIT 1;

  IF v_routine_id IS NULL THEN
    RAISE NOTICE 'Se omite la actualización: Melanie todavía no tiene rutina demo.';
    RETURN;
  END IF;

  SELECT id INTO v_phase_id
  FROM routine_phases
  WHERE routine_id = v_routine_id AND phase_number = 1
  LIMIT 1;

  IF v_phase_id IS NULL THEN
    RAISE NOTICE 'Se omite la actualización: la rutina demo no tiene fase 1.';
    RETURN;
  END IF;

  WITH recorded_exercises AS (
    SELECT DISTINCT ON (ec.id)
           ec.id AS catalog_id,
           ec.name,
           COALESCE(
             NULLIF(btrim(ec.instructions), ''),
             'Sigue el movimiento del video con postura estable, rango controlado y sin dolor.'
           ) AS instructions
    FROM trainer_exercise_media tm
    JOIN exercise_catalog ec ON ec.id = tm.exercise_catalog_id
    WHERE tm.trainer_id = v_trainer_id
      AND tm.media_mime LIKE 'video/%'
      AND NULLIF(btrim(tm.media_key), '') IS NOT NULL
      AND ec.active
    ORDER BY ec.id, tm.updated_at DESC NULLS LAST, tm.created_at DESC
  )
  SELECT count(*) INTO v_video_count FROM recorded_exercises;

  IF v_video_count = 0 THEN
    RAISE NOTICE 'Se omite la actualización: Melanie todavía no tiene videos asociados.';
    RETURN;
  END IF;

  v_days := LEAST(v_video_count, 6);
  DELETE FROM routine_exercises WHERE phase_id = v_phase_id;

  WITH recorded_exercises AS (
    SELECT DISTINCT ON (ec.id)
           ec.id AS catalog_id,
           ec.name,
           COALESCE(
             NULLIF(btrim(ec.instructions), ''),
             'Sigue el movimiento del video con postura estable, rango controlado y sin dolor.'
           ) AS instructions
    FROM trainer_exercise_media tm
    JOIN exercise_catalog ec ON ec.id = tm.exercise_catalog_id
    WHERE tm.trainer_id = v_trainer_id
      AND tm.media_mime LIKE 'video/%'
      AND NULLIF(btrim(tm.media_key), '') IS NOT NULL
      AND ec.active
    ORDER BY ec.id, tm.updated_at DESC NULLS LAST, tm.created_at DESC
  ), numbered AS (
    SELECT *, row_number() OVER (ORDER BY name, catalog_id) AS ordinal
    FROM recorded_exercises
  )
  INSERT INTO routine_exercises
    (phase_id, day_number, position, exercise_catalog_id, name,
     sets, reps, rest_seconds, instructions)
  SELECT v_phase_id,
         ((ordinal - 1) % v_days + 1)::smallint,
         (((ordinal - 1) / v_days) + 1)::smallint,
         catalog_id,
         name,
         3,
         '10-12',
         60,
         instructions
  FROM numbered
  ORDER BY ordinal;

  GET DIAGNOSTICS v_inserted_count = ROW_COUNT;
  IF v_inserted_count <> v_video_count THEN
    RAISE EXCEPTION 'Rutina demo incompleta: se esperaban % ejercicios con video y se insertaron %.',
      v_video_count, v_inserted_count;
  END IF;

  UPDATE routines SET days_per_week = v_days WHERE id = v_routine_id;
  UPDATE routine_phases
  SET status = 'published', published_at = COALESCE(published_at, now())
  WHERE id = v_phase_id;
END
$migration$;
