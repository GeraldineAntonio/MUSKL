-- Catalog entries and technique descriptions for the trainer exercise clips.
-- Trainer-specific media is stored separately in trainer_exercise_media.
INSERT INTO exercise_catalog (name, muscle_group, equipment, instructions, active) VALUES
  ('Subida al cajón', 'Pierna completa', 'Peso corporal',
   'Colócate frente a un cajón o banco estable y apoya por completo un pie sobre la superficie. Inclina ligeramente el torso, mantén la rodilla alineada con el pie y empuja con esa pierna para subir sin impulsarte con la de atrás. Baja despacio y alterna el lado.', true),
  ('Sentadilla libre con barra', 'Cuádriceps', 'Barra',
   'Coloca la barra sobre la parte alta de la espalda y sujétala con firmeza. Separa los pies aproximadamente al ancho de los hombros. Lleva la cadera hacia atrás y flexiona las rodillas siguiendo la dirección de los pies; desciende hasta un rango cómodo y vuelve empujando el suelo. Mantén el tronco estable y usa solo un peso que puedas controlar.', true),
  ('Sentadilla en máquina Smith', 'Cuádriceps', 'Máquina',
   'Ajusta la barra sobre la parte alta de la espalda y coloca los pies en una posición cómoda delante de ella. Desbloquea la barra, flexiona cadera y rodillas manteniendo la espalda estable y las rodillas alineadas con los pies. Empuja el suelo para subir y vuelve a bloquear la barra al terminar.', true),
  ('Hip thrust en máquina', 'Glúteos', 'Máquina',
   'Ajusta el asiento y el apoyo para que el borde quede a la altura de la cadera. Apoya los pies firmes y coloca la pelvis bajo el cojín. Empuja con los talones y extiende la cadera hasta alinear el torso con los muslos, sin arquear la espalda. Baja lentamente y repite.', true),
  ('Elevación de talones de pie en máquina', 'Pantorrillas', 'Máquina',
   'Coloca los hombros bajo los apoyos y la parte delantera de los pies sobre la plataforma, dejando los talones libres. Baja los talones con control hasta un estiramiento cómodo y elévalos lo más alto posible sin rebotar. Mantén las rodillas extendidas pero sin bloquearlas.', true),
  ('Abducción de cadera en máquina', 'Glúteos', 'Máquina',
   'Siéntate con la espalda apoyada y coloca la parte externa de las rodillas contra los cojines. Abre las piernas de forma controlada, sin impulso, y mantén el tronco estable. Regresa lentamente hasta juntar las piernas sin dejar que el peso golpee.', true)
ON CONFLICT (name) DO UPDATE
SET instructions = COALESCE(NULLIF(exercise_catalog.instructions, ''), EXCLUDED.instructions),
    active = true;
