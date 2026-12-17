-- =============================================================================
-- 05 · Entrenamientos, récords, medidas, fotos y evaluaciones
-- =============================================================================
create table public.workouts (
  id                 uuid primary key default gen_random_uuid(), -- el teléfono puede generarlo sin conexión
  user_id            uuid not null references public.profiles on delete cascade,
  routine_id         uuid references public.routines on delete set null,
  routine_version_id uuid references public.routine_versions on delete set null,
  routine_day_id     uuid references public.routine_days on delete set null,
  title              text not null check (char_length(title) between 1 and 160),
  status             public.workout_status not null default 'in_progress',
  started_at         timestamptz not null default now(),
  finished_at        timestamptz,
  paused_at          timestamptz,
  paused_seconds     integer not null default 0 check (paused_seconds >= 0),
  notes              text check (char_length(notes) <= 2000),
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now(),
  check (finished_at is null or finished_at >= started_at),
  check (status <> 'completed' or finished_at is not null)
);
-- Permite recuperar LA sesión interrumpida: nunca hay dos abiertas.
create unique index workouts_uno_abierto_uq
  on public.workouts (user_id) where status in ('in_progress','paused');
create index workouts_historial_idx on public.workouts (user_id, started_at desc);
create index on public.workouts (routine_id);
create index on public.workouts (routine_version_id);
create index on public.workouts (routine_day_id);

create table public.workout_exercises (
  id                  uuid primary key default gen_random_uuid(),
  workout_id          uuid not null references public.workouts on delete cascade,
  exercise_id         uuid not null references public.exercises on delete restrict,
  routine_exercise_id uuid references public.routine_exercises on delete set null,
  position            smallint not null check (position > 0),
  notes               text check (char_length(notes) <= 1000),
  completed_at        timestamptz,
  unique (workout_id, position) deferrable initially immediate
);
create index on public.workout_exercises (exercise_id);
create index on public.workout_exercises (routine_exercise_id);

create table public.workout_sets (
  id                  uuid primary key default gen_random_uuid(),
  workout_exercise_id uuid not null references public.workout_exercises on delete cascade,
  position            smallint not null check (position > 0),
  type                public.set_type not null default 'working',
  weight_kg           numeric(6,2) check (weight_kg between 0 and 1000),
  reps                smallint check (reps between 0 and 1000),
  duration_seconds    integer check (duration_seconds between 0 and 86400),
  distance_m          integer check (distance_m between 0 and 1000000),
  rest_seconds        smallint check (rest_seconds between 0 and 3600),
  completed_at        timestamptz,
  updated_at          timestamptz not null default now(),
  unique (workout_exercise_id, position) deferrable initially immediate,
  check (completed_at is null or coalesce(reps, duration_seconds, distance_m) is not null)
);

create table public.personal_records (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles on delete cascade,
  exercise_id uuid not null references public.exercises on delete restrict,
  workout_id  uuid not null references public.workouts on delete cascade,
  type        public.record_type not null,
  value       numeric(12,2) not null check (value > 0),
  achieved_at timestamptz not null,
  unique (workout_id, exercise_id, type)
);
create index personal_records_mejor_idx on public.personal_records (user_id, exercise_id, type, value desc);
create index on public.personal_records (exercise_id);

create table public.workout_feedback (
  id         uuid primary key default gen_random_uuid(),
  workout_id uuid not null references public.workouts on delete cascade,
  author_id  uuid references public.profiles on delete set null,
  body       text not null check (char_length(body) between 1 and 2000),
  created_at timestamptz not null default now()
);
create index on public.workout_feedback (workout_id);

create table public.client_evaluations (
  id            uuid primary key default gen_random_uuid(),
  client_id     uuid not null references public.profiles on delete cascade,
  trainer_id    uuid references public.trainer_profiles on delete set null,
  evaluated_on  date not null default current_date,
  summary       text not null check (char_length(summary) between 1 and 4000),
  next_steps    text check (char_length(next_steps) <= 4000),
  created_at    timestamptz not null default now()
);
create index on public.client_evaluations (client_id, evaluated_on desc);

create table public.body_measurements (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references public.profiles on delete cascade,
  measured_on  date not null default current_date,
  weight_kg    numeric(5,2) check (weight_kg between 20 and 400),
  body_fat_pct numeric(4,1) check (body_fat_pct between 1 and 75),
  chest_cm     numeric(5,1) check (chest_cm between 20 and 300),
  waist_cm     numeric(5,1) check (waist_cm between 20 and 300),
  hips_cm      numeric(5,1) check (hips_cm between 20 and 300),
  arm_cm       numeric(5,1) check (arm_cm between 10 and 100),
  thigh_cm     numeric(5,1) check (thigh_cm between 20 and 150),
  calf_cm      numeric(5,1) check (calf_cm between 10 and 100),
  recorded_by  uuid references public.profiles on delete set null default auth.uid(),
  created_at   timestamptz not null default now(),
  unique (user_id, measured_on),
  check (coalesce(weight_kg, body_fat_pct, chest_cm, waist_cm, hips_cm, arm_cm, thigh_cm, calf_cm) is not null)
);

create table public.progress_photos (
  id                  uuid primary key default gen_random_uuid(),
  user_id             uuid not null references public.profiles on delete cascade,
  storage_path        text not null unique,
  pose                text not null default 'front' check (pose in ('front','side','back','other')),
  taken_on            date not null default current_date,
  shared_with_trainer boolean not null default false,
  created_at          timestamptz not null default now(),
  check (split_part(storage_path, '/', 1) = user_id::text)
);
create index on public.progress_photos (user_id, taken_on desc);

create trigger t_touch before update on public.workouts     for each row execute function private.touch_updated_at();
create trigger t_touch before update on public.workout_sets for each row execute function private.touch_updated_at();

-- ---------- Autorización ----------
create function private.owns_workout(wid uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.workouts where id = wid and user_id = (select auth.uid()))
$$;
create function private.can_view_workout(wid uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.workouts where id = wid and private.can_view_user(user_id))
$$;
create function private.workout_of(weid uuid) returns uuid
language sql stable security definer set search_path = '' as $$
  select workout_id from public.workout_exercises where id = weid
$$;

-- ---------- Consultas y cierre ----------
-- Peso inicial y actual se derivan de las mediciones: una sola fuente de verdad.
create view public.weight_summary with (security_invoker = true) as
select distinct user_id,
  first_value(weight_kg)   over asc_w  as initial_weight_kg,
  first_value(measured_on) over asc_w  as initial_measured_on,
  first_value(weight_kg)   over desc_w as current_weight_kg,
  first_value(measured_on) over desc_w as current_measured_on
from public.body_measurements where weight_kg is not null
window asc_w  as (partition by user_id order by measured_on asc),
       desc_w as (partition by user_id order by measured_on desc);

-- "¿Cuánto levanté la última vez?"
create function public.last_performance(p_exercise_id uuid)
returns table (workout_id uuid, finished_at timestamptz, "position" smallint, type public.set_type,
               weight_kg numeric, reps smallint, duration_seconds integer)
language sql stable security invoker set search_path = '' as $$
  with ultimo as (
    select w.id, w.finished_at from public.workouts w
    where w.user_id = (select auth.uid()) and w.status = 'completed'
      and exists (select 1 from public.workout_exercises e join public.workout_sets s on s.workout_exercise_id = e.id
                  where e.workout_id = w.id and e.exercise_id = p_exercise_id and s.completed_at is not null)
    order by w.finished_at desc limit 1)
  select u.id, u.finished_at, (row_number() over (order by e.position, s.position))::smallint,
         s.type, s.weight_kg, s.reps, s.duration_seconds
  from ultimo u
  join public.workout_exercises e on e.workout_id = u.id and e.exercise_id = p_exercise_id
  join public.workout_sets s on s.workout_exercise_id = e.id and s.completed_at is not null
  order by 3
$$;

-- Resumen calculado en el servidor. Las series de calentamiento no suman volumen.
create function public.workout_summary(p_workout_id uuid) returns jsonb
language sql stable security invoker set search_path = '' as $$
  with w as (select * from public.workouts where id = p_workout_id),
  t as (
    select e.workout_id, count(distinct e.id) as exercises, count(*) as sets,
           coalesce(sum(s.weight_kg * s.reps) filter (where s.type <> 'warmup'), 0) as volume
    from public.workout_exercises e join public.workout_sets s on s.workout_exercise_id = e.id
    where s.completed_at is not null and e.workout_id in (
      select p_workout_id union all
      (select x.id from public.workouts x join w on x.user_id = w.user_id
        where x.status = 'completed' and x.id <> w.id and x.started_at < w.started_at
          and ((w.routine_id is not null and x.routine_id = w.routine_id and x.title = w.title)
               or (w.routine_id is null and x.title = w.title))
        order by x.started_at desc limit 1))
    group by e.workout_id)
  select jsonb_build_object(
    'workout_id', w.id,
    'duration_seconds', greatest(0, extract(epoch from coalesce(w.finished_at, now()) - w.started_at)::int - w.paused_seconds),
    'exercises', coalesce((select exercises from t where workout_id = w.id), 0),
    'sets',      coalesce((select sets      from t where workout_id = w.id), 0),
    'volume_kg', coalesce((select volume    from t where workout_id = w.id), 0),
    'previous_volume_kg', (select volume from t where workout_id <> w.id),
    'records', coalesce((select jsonb_agg(jsonb_build_object('exercise', x.name, 'type', r.type, 'value', r.value)
                                order by x.name, r.type)
                         from public.personal_records r join public.exercises x on x.id = r.exercise_id
                         where r.workout_id = w.id), '[]'::jsonb))
  from w
$$;

create function public.finish_workout(p_workout_id uuid, p_finished_at timestamptz default now()) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare w public.workouts; me uuid := (select auth.uid()); extra int := 0;
begin
  select * into w from public.workouts where id = p_workout_id and user_id = me for update;
  if not found then raise exception 'workout_not_found' using errcode = 'P0002'; end if;
  if w.status = 'completed' then return public.workout_summary(w.id); end if; -- reintento tras perder la red
  if w.status = 'discarded' then raise exception 'workout_discarded' using errcode = '55000'; end if;
  if not exists (select 1 from public.workout_exercises e join public.workout_sets s on s.workout_exercise_id = e.id
                 where e.workout_id = w.id and s.completed_at is not null) then
    raise exception 'workout_is_empty' using errcode = '23514';
  end if;
  p_finished_at := greatest(w.started_at, least(p_finished_at, now()));
  if w.paused_at is not null then
    extra := greatest(0, extract(epoch from p_finished_at - w.paused_at)::int);
  end if;
  update public.workouts set status = 'completed', finished_at = p_finished_at,
         paused_at = null, paused_seconds = paused_seconds + extra where id = w.id;

  insert into public.personal_records (user_id, exercise_id, workout_id, type, value, achieved_at)
  select me, c.exercise_id, w.id, c.type, c.value, p_finished_at
  from (
    select e.exercise_id, v.type, round(max(v.value), 2) as value
    from public.workout_exercises e
    join public.workout_sets s on s.workout_exercise_id = e.id
    cross join lateral (values
      ('max_weight'::public.record_type,    case when s.reps > 0 then s.weight_kg end),
      -- Epley; sobre 12 repeticiones la estimación deja de ser confiable
      ('estimated_1rm'::public.record_type, case when s.reps = 1 then s.weight_kg
                                                 when s.reps between 2 and 12 then s.weight_kg * (1 + s.reps / 30.0) end),
      ('max_reps'::public.record_type,      case when coalesce(s.weight_kg, 0) = 0 then s.reps::numeric end)
    ) v(type, value)
    where e.workout_id = w.id and s.completed_at is not null and s.type <> 'warmup' and v.value > 0
    group by 1, 2
    union all
    select e.exercise_id, 'max_session_volume', sum(s.weight_kg * s.reps)
    from public.workout_exercises e join public.workout_sets s on s.workout_exercise_id = e.id
    where e.workout_id = w.id and s.completed_at is not null and s.type <> 'warmup'
    group by 1 having sum(s.weight_kg * s.reps) > 0
  ) c
  where c.value > coalesce((select max(r.value) from public.personal_records r
        where r.user_id = me and r.exercise_id = c.exercise_id and r.type = c.type), 0);
  return public.workout_summary(w.id);
end $$;

-- Un entrenamiento cerrado no se reabre: sus récords ya fueron calculados.
create function private.guard_workout_status() returns trigger
language plpgsql set search_path = '' as $$
begin
  if old.status in ('completed','discarded') and new.status <> old.status then
    raise exception 'workout_already_closed' using errcode = '55000';
  end if;
  return new;
end $$;
create trigger workouts_guard before update of status on public.workouts
  for each row execute function private.guard_workout_status();

-- Medidas y fotos exigen consentimiento vigente; se comprueba en las políticas RLS.
create function private.has_consent(uid uuid, wanted public.consent_type) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.user_consents
                 where user_id = uid and consent = wanted and revoked_at is null)
$$;
