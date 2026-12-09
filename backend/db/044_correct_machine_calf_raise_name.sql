-- Normalize the catalogue entry used by the photographed routines and move
-- its existing private-R2 media associations with it.
INSERT INTO exercise_catalog (name, muscle_group, equipment, instructions, active)
VALUES (
  'Elevación de talones en máquina',
  'Pantorrillas',
  'Máquina',
  'Coloca la parte delantera de los pies en la plataforma y ajusta el apoyo sobre los hombros o los muslos, según la máquina. Baja los talones con control hasta sentir un estiramiento cómodo y elévalos sin rebotar. Mantén las rodillas estables y controla cada repetición.',
  true
)
ON CONFLICT (name) DO UPDATE SET
  muscle_group = EXCLUDED.muscle_group,
  equipment = EXCLUDED.equipment,
  instructions = EXCLUDED.instructions,
  active = true;

DO $$
DECLARE
  canonical_id uuid;
  legacy_id uuid;
BEGIN
  SELECT id INTO canonical_id
  FROM exercise_catalog
  WHERE name = 'Elevación de talones en máquina';

  FOR legacy_id IN
    SELECT id FROM exercise_catalog
    WHERE lower(name) IN (
      lower('Elevación de pantorrilla en máquina'),
      lower('Elevación de pantorrillas en máquina')
    ) AND id <> canonical_id
  LOOP
    INSERT INTO trainer_exercise_media
      (trainer_id, exercise_catalog_id, media_key, media_mime)
    SELECT trainer_id, canonical_id, media_key, media_mime
    FROM trainer_exercise_media
    WHERE exercise_catalog_id = legacy_id
    ON CONFLICT (trainer_id, exercise_catalog_id) DO UPDATE SET
      media_key = EXCLUDED.media_key,
      media_mime = EXCLUDED.media_mime,
      updated_at = now();

    UPDATE routine_exercises
    SET exercise_catalog_id = canonical_id,
        name = 'Elevación de talones en máquina'
    WHERE exercise_catalog_id = legacy_id
       OR lower(name) IN (
         lower('Elevación de pantorrilla en máquina'),
         lower('Elevación de pantorrillas en máquina')
       );

    DELETE FROM trainer_exercise_media WHERE exercise_catalog_id = legacy_id;
    DELETE FROM exercise_catalog WHERE id = legacy_id;
  END LOOP;

  UPDATE routine_exercises
  SET exercise_catalog_id = canonical_id,
      name = 'Elevación de talones en máquina'
  WHERE lower(name) IN (
    lower('Elevación de pantorrilla en máquina'),
    lower('Elevación de pantorrillas en máquina')
  );

  -- Melanie's machine clip was previously catalogued as a seated calf raise.
  INSERT INTO trainer_exercise_media
    (trainer_id, exercise_catalog_id, media_key, media_mime)
  SELECT trainer.id, canonical_id, old_media.media_key, old_media.media_mime
  FROM users trainer
  JOIN trainer_exercise_media old_media ON old_media.trainer_id = trainer.id
  JOIN exercise_catalog old_exercise
    ON old_exercise.id = old_media.exercise_catalog_id
  WHERE lower(trainer.email) = lower('bodyfitness.coatza2024@gmail.com')
    AND trainer.role = 'trainer'
    AND old_exercise.name = 'Elevación de pantorrillas sentado'
  ON CONFLICT (trainer_id, exercise_catalog_id) DO UPDATE SET
    media_key = EXCLUDED.media_key,
    media_mime = EXCLUDED.media_mime,
    updated_at = now();

  DELETE FROM trainer_exercise_media media
  USING users trainer, exercise_catalog old_exercise
  WHERE media.trainer_id = trainer.id
    AND media.exercise_catalog_id = old_exercise.id
    AND lower(trainer.email) = lower('bodyfitness.coatza2024@gmail.com')
    AND trainer.role = 'trainer'
    AND old_exercise.name = 'Elevación de pantorrillas sentado';
END $$;
