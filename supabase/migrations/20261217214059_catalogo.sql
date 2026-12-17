-- =============================================================================
-- 10 · Catálogo inicial: grupos musculares, equipamiento, ejercicios y rutinas
--     sugeridas. Textos propios. Sin imágenes ni videos: se suben desde el panel
--     declarando su licencia. Contenido por validar con la entrenadora.
-- =============================================================================

insert into public.muscle_groups (slug, name, position) values
  ('pecho', 'Pecho', 1),
  ('espalda', 'Espalda', 2),
  ('biceps', 'Bíceps', 3),
  ('triceps', 'Tríceps', 4),
  ('hombros', 'Hombros', 5),
  ('trapecio', 'Trapecio', 6),
  ('antebrazos', 'Antebrazos', 7),
  ('abdomen', 'Abdomen', 8),
  ('cuadriceps', 'Cuádriceps', 9),
  ('isquiotibiales', 'Isquiotibiales', 10),
  ('gluteos', 'Glúteos', 11),
  ('pantorrillas', 'Pantorrillas', 12),
  ('cardio', 'Cardio', 13),
  ('cuerpo-completo', 'Cuerpo completo', 14);

insert into public.equipment (slug, name, position) values
  ('sin-equipo', 'Sin equipo', 1),
  ('mancuernas', 'Mancuernas', 2),
  ('barra', 'Barra y discos', 3),
  ('banco', 'Banco', 4),
  ('rack', 'Rack o jaula', 5),
  ('maquina', 'Máquinas', 6),
  ('polea', 'Poleas', 7),
  ('banda', 'Bandas elásticas', 8),
  ('barra-dominadas', 'Barra de dominadas', 9),
  ('kettlebell', 'Kettlebell', 10),
  ('cardio', 'Máquina de cardio', 11);

insert into public.exercises (slug, name, description, type, difficulty, primary_muscle_group_id,
  instructions, technique, common_mistakes, safety_tips, is_published) values
  ('press-banca', 'Press de banca', 'Empuje horizontal con barra, base del trabajo de pecho.', 'barbell', 'intermediate', (select id from public.muscle_groups where slug = 'pecho'),
   array['Acuéstate con los ojos bajo la barra y los pies firmes en el suelo','Junta las escápulas y toma la barra algo más ancho que los hombros','Baja con control hasta la parte media del pecho','Empuja hasta extender los codos sin perder la posición de la espalda'],
   'Codos a unos 45–70° del torso y antebrazos verticales abajo.',
   array['Rebotar la barra en el pecho','Despegar los glúteos del banco','Abrir los codos en ángulo recto'],
   array['Usa topes de seguridad o pide ayuda en series pesadas','No uses agarre sin pulgar'], true),
  ('press-inclinado-mancuernas', 'Press inclinado con mancuernas', 'Empuje inclinado que enfatiza la parte alta del pecho.', 'dumbbell', 'beginner', (select id from public.muscle_groups where slug = 'pecho'),
   array['Ajusta el banco entre 30 y 45°','Lleva las mancuernas a la altura del pecho','Empuja hacia arriba acercándolas sin chocarlas','Baja hasta sentir estiramiento cómodo'],
   'Muñecas rectas y escápulas apoyadas durante toda la serie.',
   array['Inclinar demasiado el banco','Bajar sin control'],
   array['Sube las mancuernas con ayuda de las rodillas'], true),
  ('aperturas-polea', 'Aperturas en polea', 'Aislamiento de pecho con tensión constante.', 'cable', 'intermediate', (select id from public.muscle_groups where slug = 'pecho'),
   array['Ubica las poleas a la altura del pecho y da un paso adelante','Flexiona levemente los codos','Junta las manos al frente en arco','Vuelve con control'],
   'El ángulo del codo casi no cambia en el recorrido.',
   array['Convertirlo en un press','Usar impulso del torso'],
   array['Detente si sientes dolor en la parte anterior del hombro'], true),
  ('flexiones', 'Flexiones de brazos', 'Empuje con el peso corporal, adaptable a cualquier nivel.', 'bodyweight', 'beginner', (select id from public.muscle_groups where slug = 'pecho'),
   array['Apoya las manos algo más ancho que los hombros','Alinea cabeza, cadera y talones','Baja el pecho cerca del suelo','Empuja hasta extender los codos'],
   'Abdomen y glúteos activos para mantener el cuerpo en línea.',
   array['Hundir la cadera','Recorrido incompleto'],
   array['Si molestan las muñecas, usa apoyos o puños cerrados'], true),
  ('dominadas', 'Dominadas', 'Tracción vertical con el peso corporal.', 'bodyweight', 'advanced', (select id from public.muscle_groups where slug = 'espalda'),
   array['Cuélgate con agarre prono algo más ancho que los hombros','Baja los hombros antes de tirar','Sube hasta pasar la barbilla sobre la barra','Desciende hasta extender los brazos'],
   'Lleva los codos hacia las costillas.',
   array['Balancearse','Bajar en caída libre'],
   array['Usa banda de asistencia si no completas 5 repeticiones limpias'], true),
  ('jalon-al-pecho', 'Jalón al pecho', 'Tracción vertical en polea, regulable para todo nivel.', 'cable', 'beginner', (select id from public.muscle_groups where slug = 'espalda'),
   array['Ajusta el apoyo de muslos y toma la barra','Inclina levemente el torso atrás','Lleva la barra a la parte alta del pecho','Regresa con control'],
   'Inicia el movimiento bajando los hombros.',
   array['Tirar por detrás del cuello','Balancear el torso'],
   array['No sueltes la barra de golpe'], true),
  ('remo-barra', 'Remo con barra', 'Tracción horizontal con torso inclinado.', 'barbell', 'intermediate', (select id from public.muscle_groups where slug = 'espalda'),
   array['Lleva la cadera atrás con la espalda neutra','Toma la barra algo más ancho que los hombros','Tira hacia el ombligo','Baja hasta extender los brazos'],
   'El torso se mantiene fijo durante la serie.',
   array['Redondear la espalda','Usar impulso de piernas'],
   array['Baja el peso si no mantienes la espalda neutra'], true),
  ('remo-mancuerna', 'Remo con mancuerna a una mano', 'Tracción unilateral con apoyo.', 'dumbbell', 'beginner', (select id from public.muscle_groups where slug = 'espalda'),
   array['Apoya una mano y una rodilla en el banco','Deja colgar la mancuerna con la espalda plana','Tira el codo hacia la cadera','Baja con control'],
   'Evita rotar el torso al subir.',
   array['Tirar hacia el hombro','Encoger el cuello'],
   array['Mantén el cuello alineado con la columna'], true),
  ('remo-polea-baja', 'Remo en polea baja', 'Tracción horizontal sentada.', 'cable', 'beginner', (select id from public.muscle_groups where slug = 'espalda'),
   array['Siéntate con rodillas semiflexionadas','Endereza el torso','Lleva el agarre al abdomen juntando escápulas','Extiende los brazos con control'],
   'Torso casi vertical, sin mecerse.',
   array['Balancear la espalda','Encoger los hombros'],
   array['Toma el agarre flexionando rodillas, no la espalda'], true),
  ('curl-biceps-mancuernas', 'Curl de bíceps con mancuernas', 'Flexión de codo básica para bíceps.', 'dumbbell', 'beginner', (select id from public.muscle_groups where slug = 'biceps'),
   array['De pie, mancuernas a los lados','Flexiona los codos girando las palmas hacia arriba','Aprieta un instante arriba','Baja lento'],
   'Codos pegados al costado.',
   array['Balancear el cuerpo','Adelantar los codos'],
   array['Reduce el peso si arqueas la espalda'], true),
  ('curl-martillo', 'Curl martillo', 'Flexión de codo con agarre neutro.', 'dumbbell', 'beginner', (select id from public.muscle_groups where slug = 'biceps'),
   array['Sostén las mancuernas con las palmas enfrentadas','Flexiona sin girar la muñeca','Baja con control'],
   'Muñeca firme y alineada.',
   array['Usar impulso','Subir los hombros'],
   array['Evita cargas que te obliguen a mecerte'], true),
  ('extension-triceps-polea', 'Extensión de tríceps en polea', 'Aislamiento de tríceps con polea alta.', 'cable', 'beginner', (select id from public.muscle_groups where slug = 'triceps'),
   array['Toma la barra o cuerda con codos flexionados','Extiende los codos hacia abajo','Vuelve hasta unos 90°'],
   'Solo se mueve el antebrazo.',
   array['Separar los codos','Inclinarse sobre el peso'],
   array['Detente si hay dolor en el codo'], true),
  ('fondos-banco', 'Fondos en banco', 'Empuje de tríceps con peso corporal.', 'bodyweight', 'beginner', (select id from public.muscle_groups where slug = 'triceps'),
   array['Apoya las manos en el borde del banco','Adelanta los pies y baja la cadera','Flexiona los codos hasta 90° como máximo','Empuja hacia arriba'],
   'Espalda cerca del banco.',
   array['Bajar en exceso','Abrir los codos'],
   array['Evítalo si tienes molestias de hombro'], true),
  ('press-militar', 'Press militar con barra', 'Empuje vertical de pie.', 'barbell', 'intermediate', (select id from public.muscle_groups where slug = 'hombros'),
   array['Apoya la barra en la parte alta del pecho','Activa abdomen y glúteos','Empuja en línea recta sobre la cabeza','Baja con control a la clavícula'],
   'Aparta levemente la cabeza al pasar la barra.',
   array['Arquear la zona lumbar','Empujar hacia adelante'],
   array['Usa rack para sacar la barra'], true),
  ('press-hombros-mancuernas', 'Press de hombros con mancuernas', 'Empuje vertical sentado con mancuernas.', 'dumbbell', 'beginner', (select id from public.muscle_groups where slug = 'hombros'),
   array['Siéntate con respaldo y mancuernas a la altura de las orejas','Empuja hacia arriba','Baja hasta la altura de las orejas'],
   'Antebrazos verticales.',
   array['Arquear la espalda','Chocar las mancuernas'],
   array['Pide ayuda para ubicar mancuernas pesadas'], true),
  ('elevaciones-laterales', 'Elevaciones laterales', 'Aislamiento del deltoides lateral.', 'dumbbell', 'beginner', (select id from public.muscle_groups where slug = 'hombros'),
   array['De pie con leve flexión de codos','Eleva los brazos a los lados hasta la altura de los hombros','Baja lento'],
   'Guía el movimiento con los codos.',
   array['Subir por sobre los hombros','Usar impulso'],
   array['Prioriza el control por sobre la carga'], true),
  ('encogimientos-mancuernas', 'Encogimientos con mancuernas', 'Elevación de hombros para trapecio superior.', 'dumbbell', 'beginner', (select id from public.muscle_groups where slug = 'trapecio'),
   array['De pie con mancuernas a los lados','Eleva los hombros hacia las orejas','Pausa un segundo','Baja con control'],
   'Movimiento vertical, sin círculos.',
   array['Girar los hombros','Flexionar los codos'],
   array['Mantén el cuello relajado'], true),
  ('face-pull', 'Face pull en polea', 'Tracción al rostro para trapecio medio y hombro posterior.', 'cable', 'beginner', (select id from public.muscle_groups where slug = 'trapecio'),
   array['Polea a la altura del rostro con cuerda','Tira hacia la cara separando las manos','Pausa y vuelve lento'],
   'Codos altos y escápulas juntas al final.',
   array['Cargar demasiado','Inclinar el torso'],
   array['Usa cargas moderadas'], true),
  ('curl-muneca', 'Curl de muñeca con barra', 'Flexión de muñeca para antebrazo.', 'barbell', 'beginner', (select id from public.muscle_groups where slug = 'antebrazos'),
   array['Apoya los antebrazos en el banco con palmas arriba','Deja bajar la barra hacia los dedos','Flexiona las muñecas'],
   'Antebrazos apoyados todo el tiempo.',
   array['Levantar los antebrazos','Ir demasiado rápido'],
   array['Empieza con poco peso'], true),
  ('plancha', 'Plancha abdominal', 'Ejercicio isométrico de estabilidad del tronco.', 'bodyweight', 'beginner', (select id from public.muscle_groups where slug = 'abdomen'),
   array['Apoya antebrazos y puntas de los pies','Alinea hombros, cadera y talones','Aprieta abdomen y glúteos','Respira de forma continua'],
   'Pelvis en leve retroversión.',
   array['Hundir la cadera','Contener la respiración'],
   array['Detente si aparece dolor lumbar'], true),
  ('crunch', 'Crunch abdominal', 'Flexión corta de tronco.', 'bodyweight', 'beginner', (select id from public.muscle_groups where slug = 'abdomen'),
   array['Acuéstate con rodillas flexionadas','Cruza los brazos sobre el pecho','Despega los hombros del suelo','Baja con control'],
   'Acerca las costillas a la pelvis.',
   array['Tirar del cuello','Levantar toda la espalda'],
   array['Evítalo si te indicaron no flexionar la columna'], true),
  ('sentadilla-barra', 'Sentadilla con barra', 'Patrón principal de fuerza de piernas.', 'barbell', 'intermediate', (select id from public.muscle_groups where slug = 'cuadriceps'),
   array['Apoya la barra sobre los trapecios y sal del rack','Pies al ancho de hombros','Baja flexionando cadera y rodillas','Sube empujando el suelo'],
   'Rodillas en la línea de los pies y espalda neutra.',
   array['Juntar las rodillas','Levantar los talones','Redondear la espalda'],
   array['Usa topes de seguridad','Aprende primero sin carga'], true),
  ('sentadilla-goblet', 'Sentadilla goblet', 'Sentadilla con peso al frente, ideal para aprender.', 'dumbbell', 'beginner', (select id from public.muscle_groups where slug = 'cuadriceps'),
   array['Sostén la mancuerna vertical junto al pecho','Baja entre las rodillas con el torso erguido','Sube empujando con todo el pie'],
   'Codos por dentro de las rodillas abajo.',
   array['Inclinar el torso','Levantar talones'],
   array['Limita la profundidad a un rango sin dolor'], true),
  ('prensa-piernas', 'Prensa de piernas', 'Empuje de piernas guiado.', 'machine', 'beginner', (select id from public.muscle_groups where slug = 'cuadriceps'),
   array['Apoya espalda y cadera en el respaldo','Pies al ancho de hombros','Baja hasta unos 90° de rodilla','Empuja sin bloquear'],
   'La zona lumbar no se despega.',
   array['Bloquear las rodillas','Bajar hasta despegar la cadera'],
   array['Pon los seguros antes de salir'], true),
  ('zancadas-mancuernas', 'Zancadas con mancuernas', 'Trabajo unilateral de piernas.', 'dumbbell', 'beginner', (select id from public.muscle_groups where slug = 'cuadriceps'),
   array['Da un paso largo al frente','Baja hasta acercar la rodilla trasera al suelo','Empuja con el pie delantero','Alterna'],
   'Torso erguido y rodilla alineada con el pie.',
   array['Paso muy corto','Rodilla hacia adentro'],
   array['Empieza sin peso si pierdes el equilibrio'], true),
  ('peso-muerto-rumano', 'Peso muerto rumano', 'Bisagra de cadera para la cadena posterior.', 'barbell', 'intermediate', (select id from public.muscle_groups where slug = 'isquiotibiales'),
   array['De pie con la barra junto a los muslos','Lleva la cadera atrás con leve flexión de rodillas','Baja hasta sentir estiramiento','Vuelve extendiendo la cadera'],
   'La barra se desliza cerca de las piernas.',
   array['Redondear la espalda','Convertirlo en sentadilla'],
   array['Baja solo mientras mantengas la espalda neutra'], true),
  ('curl-femoral-maquina', 'Curl femoral en máquina', 'Flexión de rodilla guiada.', 'machine', 'beginner', (select id from public.muscle_groups where slug = 'isquiotibiales'),
   array['Ajusta el rodillo sobre los talones','Flexiona las rodillas','Pausa y vuelve lento'],
   'Cadera apoyada.',
   array['Levantar la cadera','Soltar el peso'],
   array['Alinea la rodilla con el eje de la máquina'], true),
  ('hip-thrust', 'Hip thrust con barra', 'Extensión de cadera con apoyo en banco.', 'barbell', 'intermediate', (select id from public.muscle_groups where slug = 'gluteos'),
   array['Apoya las escápulas en el banco y la barra en la cadera','Pies firmes al ancho de cadera','Eleva la cadera hasta alinear el torso','Baja con control'],
   'Mentón levemente recogido arriba.',
   array['Hiperextender la zona lumbar','Empujar con la punta del pie'],
   array['Usa protector en la barra'], true),
  ('puente-gluteos', 'Puente de glúteos', 'Extensión de cadera en el suelo.', 'bodyweight', 'beginner', (select id from public.muscle_groups where slug = 'gluteos'),
   array['Acuéstate con rodillas flexionadas','Eleva la cadera apretando glúteos','Pausa un segundo','Baja lento'],
   'Empuja con los talones.',
   array['Arquear la espalda','Subir por impulso'],
   array['Detente si sientes calambres'], true),
  ('elevacion-talones', 'Elevación de talones de pie', 'Extensión de tobillo para pantorrillas.', 'bodyweight', 'beginner', (select id from public.muscle_groups where slug = 'pantorrillas'),
   array['Apoya las puntas en un escalón','Baja los talones','Sube lo más alto posible','Pausa y repite'],
   'Rodillas casi extendidas.',
   array['Rebotar','Recorrido corto'],
   array['Afírmate de una superficie estable'], true),
  ('caminata-inclinada', 'Caminata inclinada en trotadora', 'Cardio de bajo impacto.', 'cardio', 'beginner', (select id from public.muscle_groups where slug = 'cardio'),
   array['Calienta 5 minutos en plano','Sube la inclinación de forma gradual','Mantén un ritmo que te permita hablar','Enfría 5 minutos'],
   'Torso erguido, sin colgarse de las barras.',
   array['Afirmarse todo el tiempo','Empezar muy rápido'],
   array['Usa el clip de seguridad','Detente ante mareo o dolor en el pecho'], true),
  ('bicicleta-estatica', 'Bicicleta estática', 'Cardio sentado y regulable.', 'cardio', 'beginner', (select id from public.muscle_groups where slug = 'cardio'),
   array['Ajusta el asiento a la altura de la cadera','Pedalea suave 5 minutos','Aumenta la resistencia','Enfría al final'],
   'Rodilla con leve flexión abajo.',
   array['Asiento muy bajo','Encorvar la espalda'],
   array['Detente ante mareo o dolor en el pecho'], true),
  ('peso-muerto', 'Peso muerto', 'Levantamiento desde el suelo que integra todo el cuerpo.', 'barbell', 'advanced', (select id from public.muscle_groups where slug = 'cuerpo-completo'),
   array['Ubica la barra sobre la mitad del pie','Toma la barra y tensa la espalda','Empuja el suelo hasta quedar de pie','Baja con control'],
   'La barra viaja pegada a las piernas.',
   array['Redondear la espalda','Tirar de golpe'],
   array['Aprende la técnica con supervisión','Termina la serie si pierdes la postura'], true),
  ('swing-kettlebell', 'Swing con kettlebell', 'Bisagra explosiva de cadera.', 'functional', 'intermediate', (select id from public.muscle_groups where slug = 'cuerpo-completo'),
   array['Kettlebell al frente, cadera atrás','Llévala entre las piernas','Extiende la cadera con fuerza','Deja que suba a la altura del pecho'],
   'La fuerza viene de la cadera, no de los brazos.',
   array['Hacer sentadilla','Levantar con los brazos'],
   array['Despeja el espacio a tu alrededor'], true),
  ('remo-banda', 'Remo con banda elástica', 'Tracción horizontal para entrenar en casa.', 'band', 'beginner', (select id from public.muscle_groups where slug = 'espalda'),
   array['Ancla la banda a la altura del ombligo','Retrocede hasta tensarla','Tira los codos hacia atrás','Vuelve lento'],
   'Escápulas juntas al final.',
   array['Encoger los hombros','Soltar la tensión'],
   array['Revisa que la banda no tenga cortes y el anclaje sea firme'], true);

insert into public.exercise_secondary_muscles
select e.id, m.id from (values
  ('press-banca','triceps'), ('press-banca','hombros'), ('press-inclinado-mancuernas','hombros'), ('press-inclinado-mancuernas','triceps'), ('aperturas-polea','hombros'), ('flexiones','triceps'), ('flexiones','abdomen'), ('dominadas','biceps'), ('dominadas','antebrazos'), ('jalon-al-pecho','biceps'), ('remo-barra','biceps'), ('remo-barra','trapecio'), ('remo-barra','isquiotibiales'), ('remo-mancuerna','biceps'), ('remo-polea-baja','biceps'), ('remo-polea-baja','trapecio'), ('curl-biceps-mancuernas','antebrazos'), ('curl-martillo','antebrazos'), ('fondos-banco','pecho'), ('fondos-banco','hombros'), ('press-militar','triceps'), ('press-militar','abdomen'), ('press-hombros-mancuernas','triceps'), ('elevaciones-laterales','trapecio'), ('encogimientos-mancuernas','antebrazos'), ('face-pull','hombros'), ('face-pull','espalda'), ('plancha','gluteos'), ('plancha','hombros'), ('sentadilla-barra','gluteos'), ('sentadilla-barra','isquiotibiales'), ('sentadilla-barra','abdomen'), ('sentadilla-goblet','gluteos'), ('sentadilla-goblet','abdomen'), ('prensa-piernas','gluteos'), ('zancadas-mancuernas','gluteos'), ('zancadas-mancuernas','isquiotibiales'), ('peso-muerto-rumano','gluteos'), ('peso-muerto-rumano','espalda'), ('curl-femoral-maquina','pantorrillas'), ('hip-thrust','isquiotibiales'), ('puente-gluteos','isquiotibiales'), ('puente-gluteos','abdomen'), ('caminata-inclinada','gluteos'), ('caminata-inclinada','pantorrillas'), ('bicicleta-estatica','cuadriceps'), ('peso-muerto','espalda'), ('peso-muerto','gluteos'), ('peso-muerto','isquiotibiales'), ('peso-muerto','trapecio'), ('swing-kettlebell','gluteos'), ('swing-kettlebell','isquiotibiales'), ('swing-kettlebell','abdomen'), ('remo-banda','biceps')
) v(e, m) join public.exercises e on e.slug = v.e join public.muscle_groups m on m.slug = v.m;

insert into public.exercise_equipment
select e.id, q.id from (values
  ('press-banca','barra'), ('press-banca','banco'), ('press-banca','rack'), ('press-inclinado-mancuernas','mancuernas'), ('press-inclinado-mancuernas','banco'), ('aperturas-polea','polea'), ('flexiones','sin-equipo'), ('dominadas','barra-dominadas'), ('jalon-al-pecho','polea'), ('jalon-al-pecho','maquina'), ('remo-barra','barra'), ('remo-mancuerna','mancuernas'), ('remo-mancuerna','banco'), ('remo-polea-baja','polea'), ('curl-biceps-mancuernas','mancuernas'), ('curl-martillo','mancuernas'), ('extension-triceps-polea','polea'), ('fondos-banco','banco'), ('press-militar','barra'), ('press-militar','rack'), ('press-hombros-mancuernas','mancuernas'), ('press-hombros-mancuernas','banco'), ('elevaciones-laterales','mancuernas'), ('encogimientos-mancuernas','mancuernas'), ('face-pull','polea'), ('curl-muneca','barra'), ('curl-muneca','banco'), ('plancha','sin-equipo'), ('crunch','sin-equipo'), ('sentadilla-barra','barra'), ('sentadilla-barra','rack'), ('sentadilla-goblet','mancuernas'), ('sentadilla-goblet','kettlebell'), ('prensa-piernas','maquina'), ('zancadas-mancuernas','mancuernas'), ('peso-muerto-rumano','barra'), ('curl-femoral-maquina','maquina'), ('hip-thrust','barra'), ('hip-thrust','banco'), ('puente-gluteos','sin-equipo'), ('elevacion-talones','sin-equipo'), ('caminata-inclinada','cardio'), ('bicicleta-estatica','cardio'), ('peso-muerto','barra'), ('swing-kettlebell','kettlebell'), ('remo-banda','banda')
) v(e, q) join public.exercises e on e.slug = v.e join public.equipment q on q.slug = v.q;

do $$
declare r uuid; v uuid; d uuid;
begin

  insert into public.routines (kind, title, description, goal, level, estimated_minutes)
  values ('suggested', 'Full Body para principiantes', 'Tres días alternados de cuerpo completo para aprender los patrones básicos. Orientación general, no es una indicación médica. Ajusta las cargas a tu nivel; si tienes una lesión, una enfermedad o estás embarazada, consulta antes a un profesional de la salud.', 'general_conditioning', 'beginner', 50) returning id into r;
  insert into public.routine_versions (routine_id, version_number) values (r, 1) returning id into v;

  insert into public.routine_days (routine_version_id, position, name, weekday) values (v, 1, 'Día A', 1) returning id into d;

  insert into public.routine_exercises (routine_day_id, exercise_id, position, target_sets, reps_min, reps_max, target_seconds, rest_seconds)
  select d, e.id, x.p, x.s, x.lo::smallint, x.hi::smallint, x.sec::int, x.rest from (values ('sentadilla-goblet', 1, 3, 10, 12, null, 90), ('flexiones', 2, 3, 8, 12, null, 90), ('remo-mancuerna', 3, 3, 10, 12, null, 90), ('puente-gluteos', 4, 3, 12, 15, null, 60), ('plancha', 5, 3, null, null, 30, 60)) x(slug, p, s, lo, hi, sec, rest)
  join public.exercises e on e.slug = x.slug;

  insert into public.routine_days (routine_version_id, position, name, weekday) values (v, 2, 'Día B', 3) returning id into d;

  insert into public.routine_exercises (routine_day_id, exercise_id, position, target_sets, reps_min, reps_max, target_seconds, rest_seconds)
  select d, e.id, x.p, x.s, x.lo::smallint, x.hi::smallint, x.sec::int, x.rest from (values ('prensa-piernas', 1, 3, 10, 12, null, 90), ('press-hombros-mancuernas', 2, 3, 8, 12, null, 90), ('jalon-al-pecho', 3, 3, 10, 12, null, 90), ('curl-femoral-maquina', 4, 3, 12, 15, null, 60), ('crunch', 5, 3, 12, 15, null, 60)) x(slug, p, s, lo, hi, sec, rest)
  join public.exercises e on e.slug = x.slug;

  insert into public.routine_days (routine_version_id, position, name, weekday) values (v, 3, 'Día C', 5) returning id into d;

  insert into public.routine_exercises (routine_day_id, exercise_id, position, target_sets, reps_min, reps_max, target_seconds, rest_seconds)
  select d, e.id, x.p, x.s, x.lo::smallint, x.hi::smallint, x.sec::int, x.rest from (values ('zancadas-mancuernas', 1, 3, 10, 12, null, 90), ('press-inclinado-mancuernas', 2, 3, 8, 12, null, 90), ('remo-polea-baja', 3, 3, 10, 12, null, 90), ('elevacion-talones', 4, 3, 15, 20, null, 60), ('plancha', 5, 3, null, null, 30, 60)) x(slug, p, s, lo, hi, sec, rest)
  join public.exercises e on e.slug = x.slug;

  update public.routine_versions set status = 'published', published_at = now() where id = v;
  update public.routines set current_version_id = v where id = r;

  insert into public.routines (kind, title, description, goal, level, estimated_minutes)
  values ('suggested', 'Push Pull Legs', 'Tres días divididos en empuje, tracción y piernas. Orientación general, no es una indicación médica. Ajusta las cargas a tu nivel; si tienes una lesión, una enfermedad o estás embarazada, consulta antes a un profesional de la salud.', 'hypertrophy', 'intermediate', 65) returning id into r;
  insert into public.routine_versions (routine_id, version_number) values (r, 1) returning id into v;

  insert into public.routine_days (routine_version_id, position, name, weekday) values (v, 1, 'Empuje', 1) returning id into d;

  insert into public.routine_exercises (routine_day_id, exercise_id, position, target_sets, reps_min, reps_max, target_seconds, rest_seconds)
  select d, e.id, x.p, x.s, x.lo::smallint, x.hi::smallint, x.sec::int, x.rest from (values ('press-banca', 1, 4, 6, 10, null, 150), ('press-inclinado-mancuernas', 2, 3, 8, 12, null, 90), ('elevaciones-laterales', 3, 3, 12, 15, null, 60), ('extension-triceps-polea', 4, 3, 10, 15, null, 60)) x(slug, p, s, lo, hi, sec, rest)
  join public.exercises e on e.slug = x.slug;

  insert into public.routine_days (routine_version_id, position, name, weekday) values (v, 2, 'Tracción', 3) returning id into d;

  insert into public.routine_exercises (routine_day_id, exercise_id, position, target_sets, reps_min, reps_max, target_seconds, rest_seconds)
  select d, e.id, x.p, x.s, x.lo::smallint, x.hi::smallint, x.sec::int, x.rest from (values ('dominadas', 1, 4, 5, 10, null, 150), ('remo-barra', 2, 3, 8, 12, null, 120), ('face-pull', 3, 3, 12, 15, null, 60), ('curl-biceps-mancuernas', 4, 3, 10, 12, null, 60)) x(slug, p, s, lo, hi, sec, rest)
  join public.exercises e on e.slug = x.slug;

  insert into public.routine_days (routine_version_id, position, name, weekday) values (v, 3, 'Piernas', 5) returning id into d;

  insert into public.routine_exercises (routine_day_id, exercise_id, position, target_sets, reps_min, reps_max, target_seconds, rest_seconds)
  select d, e.id, x.p, x.s, x.lo::smallint, x.hi::smallint, x.sec::int, x.rest from (values ('sentadilla-barra', 1, 4, 6, 10, null, 180), ('peso-muerto-rumano', 2, 3, 8, 12, null, 120), ('curl-femoral-maquina', 3, 3, 10, 15, null, 75), ('elevacion-talones', 4, 4, 12, 20, null, 60)) x(slug, p, s, lo, hi, sec, rest)
  join public.exercises e on e.slug = x.slug;

  update public.routine_versions set status = 'published', published_at = now() where id = v;
  update public.routines set current_version_id = v where id = r;

  insert into public.routines (kind, title, description, goal, level, estimated_minutes)
  values ('suggested', 'Torso y pierna, fuerza', 'Cuatro días con prioridad en los levantamientos principales. Orientación general, no es una indicación médica. Ajusta las cargas a tu nivel; si tienes una lesión, una enfermedad o estás embarazada, consulta antes a un profesional de la salud.', 'strength', 'intermediate', 70) returning id into r;
  insert into public.routine_versions (routine_id, version_number) values (r, 1) returning id into v;

  insert into public.routine_days (routine_version_id, position, name, weekday) values (v, 1, 'Torso 1', 1) returning id into d;

  insert into public.routine_exercises (routine_day_id, exercise_id, position, target_sets, reps_min, reps_max, target_seconds, rest_seconds)
  select d, e.id, x.p, x.s, x.lo::smallint, x.hi::smallint, x.sec::int, x.rest from (values ('press-banca', 1, 5, 3, 5, null, 180), ('remo-barra', 2, 4, 5, 8, null, 150), ('press-militar', 3, 3, 6, 8, null, 120), ('curl-martillo', 4, 3, 8, 12, null, 60)) x(slug, p, s, lo, hi, sec, rest)
  join public.exercises e on e.slug = x.slug;

  insert into public.routine_days (routine_version_id, position, name, weekday) values (v, 2, 'Pierna 1', 2) returning id into d;

  insert into public.routine_exercises (routine_day_id, exercise_id, position, target_sets, reps_min, reps_max, target_seconds, rest_seconds)
  select d, e.id, x.p, x.s, x.lo::smallint, x.hi::smallint, x.sec::int, x.rest from (values ('sentadilla-barra', 1, 5, 3, 5, null, 210), ('peso-muerto-rumano', 2, 3, 6, 8, null, 150), ('plancha', 3, 3, null, null, 45, 60)) x(slug, p, s, lo, hi, sec, rest)
  join public.exercises e on e.slug = x.slug;

  insert into public.routine_days (routine_version_id, position, name, weekday) values (v, 3, 'Torso 2', 4) returning id into d;

  insert into public.routine_exercises (routine_day_id, exercise_id, position, target_sets, reps_min, reps_max, target_seconds, rest_seconds)
  select d, e.id, x.p, x.s, x.lo::smallint, x.hi::smallint, x.sec::int, x.rest from (values ('press-militar', 1, 5, 3, 5, null, 180), ('dominadas', 2, 4, 5, 8, null, 150), ('press-inclinado-mancuernas', 3, 3, 8, 10, null, 90), ('extension-triceps-polea', 4, 3, 8, 12, null, 60)) x(slug, p, s, lo, hi, sec, rest)
  join public.exercises e on e.slug = x.slug;

  insert into public.routine_days (routine_version_id, position, name, weekday) values (v, 4, 'Pierna 2', 5) returning id into d;

  insert into public.routine_exercises (routine_day_id, exercise_id, position, target_sets, reps_min, reps_max, target_seconds, rest_seconds)
  select d, e.id, x.p, x.s, x.lo::smallint, x.hi::smallint, x.sec::int, x.rest from (values ('peso-muerto', 1, 4, 3, 5, null, 210), ('prensa-piernas', 2, 3, 8, 10, null, 120), ('hip-thrust', 3, 3, 6, 10, null, 120), ('elevacion-talones', 4, 3, 12, 15, null, 60)) x(slug, p, s, lo, hi, sec, rest)
  join public.exercises e on e.slug = x.slug;

  update public.routine_versions set status = 'published', published_at = now() where id = v;
  update public.routines set current_version_id = v where id = r;

  insert into public.routines (kind, title, description, goal, level, estimated_minutes)
  values ('suggested', 'En casa con mancuernas', 'Tres sesiones breves con mancuernas y peso corporal. Orientación general, no es una indicación médica. Ajusta las cargas a tu nivel; si tienes una lesión, una enfermedad o estás embarazada, consulta antes a un profesional de la salud.', 'toning', 'beginner', 40) returning id into r;
  insert into public.routine_versions (routine_id, version_number) values (r, 1) returning id into v;

  insert into public.routine_days (routine_version_id, position, name, weekday) values (v, 1, 'Sesión 1', 1) returning id into d;

  insert into public.routine_exercises (routine_day_id, exercise_id, position, target_sets, reps_min, reps_max, target_seconds, rest_seconds)
  select d, e.id, x.p, x.s, x.lo::smallint, x.hi::smallint, x.sec::int, x.rest from (values ('sentadilla-goblet', 1, 3, 12, 15, null, 60), ('flexiones', 2, 3, 8, 15, null, 60), ('remo-mancuerna', 3, 3, 12, 15, null, 60), ('plancha', 4, 3, null, null, 30, 45)) x(slug, p, s, lo, hi, sec, rest)
  join public.exercises e on e.slug = x.slug;

  insert into public.routine_days (routine_version_id, position, name, weekday) values (v, 2, 'Sesión 2', 3) returning id into d;

  insert into public.routine_exercises (routine_day_id, exercise_id, position, target_sets, reps_min, reps_max, target_seconds, rest_seconds)
  select d, e.id, x.p, x.s, x.lo::smallint, x.hi::smallint, x.sec::int, x.rest from (values ('zancadas-mancuernas', 1, 3, 10, 12, null, 60), ('elevaciones-laterales', 2, 3, 12, 15, null, 45), ('curl-biceps-mancuernas', 3, 3, 12, 15, null, 45), ('crunch', 4, 3, 15, 20, null, 45)) x(slug, p, s, lo, hi, sec, rest)
  join public.exercises e on e.slug = x.slug;

  insert into public.routine_days (routine_version_id, position, name, weekday) values (v, 3, 'Sesión 3', 5) returning id into d;

  insert into public.routine_exercises (routine_day_id, exercise_id, position, target_sets, reps_min, reps_max, target_seconds, rest_seconds)
  select d, e.id, x.p, x.s, x.lo::smallint, x.hi::smallint, x.sec::int, x.rest from (values ('puente-gluteos', 1, 4, 15, 20, null, 45), ('remo-banda', 2, 3, 12, 15, null, 60), ('curl-martillo', 3, 3, 12, 15, null, 45), ('elevacion-talones', 4, 3, 15, 20, null, 45)) x(slug, p, s, lo, hi, sec, rest)
  join public.exercises e on e.slug = x.slug;

  update public.routine_versions set status = 'published', published_at = now() where id = v;
  update public.routines set current_version_id = v where id = r;

end $$;
