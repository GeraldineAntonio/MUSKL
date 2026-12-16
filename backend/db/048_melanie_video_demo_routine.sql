-- Add a demo routine to Melanie Oc's trainer library using only her own videos.
-- It is intentionally not assigned to any client.
DO $migration$
DECLARE
  v_trainer_id uuid;
  v_gym_id uuid;
  v_routine_id uuid;
  v_phase_id uuid;
  v_video_count integer;
  v_existing_count integer;
  v_inserted_count integer;
BEGIN
  SELECT id, gym_id INTO v_trainer_id, v_gym_id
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

  SELECT count(*) INTO v_video_count
  FROM trainer_exercise_media tm
  JOIN exercise_catalog ec ON ec.id = tm.exercise_catalog_id
  WHERE tm.trainer_id = v_trainer_id
    AND tm.media_mime LIKE 'video/%'
    AND NULLIF(btrim(tm.media_key), '') IS NOT NULL
    AND ec.active;

  IF v_video_count = 0 THEN
    RAISE NOTICE 'Se omite la rutina demo: Melanie todavía no tiene videos asociados.';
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
    INSERT INTO routines (gym_id, trainer_id, name, goal, days_per_week)
    VALUES (v_gym_id, v_trainer_id, 'DEMO · Ejercicios con video', 'Masa muscular', 3)
    RETURNING id INTO v_routine_id;
  END IF;

  SELECT id INTO v_phase_id
  FROM routine_phases
  WHERE routine_id = v_routine_id AND phase_number = 1
  LIMIT 1;

  IF v_phase_id IS NULL THEN
    INSERT INTO routine_phases
      (routine_id, phase_number, name, duration_weeks, status, published_at)
    VALUES (v_routine_id, 1, 'Demo · Videos', 8, 'published', now())
    RETURNING id INTO v_phase_id;
  END IF;

  SELECT count(*) INTO v_existing_count
  FROM routine_exercises
  WHERE phase_id = v_phase_id AND active;

  IF v_existing_count > 0 THEN
    RAISE NOTICE 'La rutina demo ya tiene ejercicios; se conserva sin cambios.';
    RETURN;
  END IF;

  WITH recorded_exercises AS (
    SELECT ec.id AS catalog_id,
           ec.name,
           COALESCE(
             NULLIF(btrim(ec.instructions), ''),
             'Sigue el movimiento mostrado en el video, mantén una postura estable y controla el regreso.'
           ) AS instructions,
           row_number() OVER (ORDER BY ec.muscle_group, ec.name) AS ordinal
    FROM trainer_exercise_media tm
    JOIN exercise_catalog ec ON ec.id = tm.exercise_catalog_id
    WHERE tm.trainer_id = v_trainer_id
      AND tm.media_mime LIKE 'video/%'
      AND NULLIF(btrim(tm.media_key), '') IS NOT NULL
      AND ec.active
  )
  INSERT INTO routine_exercises
    (phase_id, day_number, position, exercise_catalog_id, name,
     sets, reps, rest_seconds, instructions)
  SELECT v_phase_id,
         ((ordinal - 1) % 3 + 1)::smallint,
         (((ordinal - 1) / 3) + 1)::smallint,
         catalog_id,
         name,
         3,
         '10-12',
         60,
         instructions
  FROM recorded_exercises
  ORDER BY ordinal;

  GET DIAGNOSTICS v_inserted_count = ROW_COUNT;
  IF v_inserted_count <> v_video_count THEN
    RAISE EXCEPTION 'Rutina demo incompleta: se esperaban % ejercicios con video y se insertaron %.',
      v_video_count, v_inserted_count;
  END IF;

  UPDATE routine_phases
  SET status = 'published', published_at = COALESCE(published_at, now())
  WHERE id = v_phase_id;
END
$migration$;
