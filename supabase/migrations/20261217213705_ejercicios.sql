-- =============================================================================
-- 03 · Biblioteca de ejercicios (administrable sin tocar código)
-- =============================================================================
create table public.muscle_groups (
  id       smallint generated always as identity primary key,
  slug     text not null unique,
  name     text not null unique,
  position smallint not null default 0
);
create table public.equipment (
  id       smallint generated always as identity primary key,
  slug     text not null unique,
  name     text not null unique,
  position smallint not null default 0
);

create table public.exercises (
  id                      uuid primary key default gen_random_uuid(),
  slug                    text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name                    text not null check (char_length(name) between 2 and 120),
  description             text not null default '',
  type                    public.exercise_type not null,
  difficulty              public.experience_level not null default 'beginner',
  primary_muscle_group_id smallint not null references public.muscle_groups,
  instructions            text[] not null default '{}',
  technique               text not null default '',
  common_mistakes         text[] not null default '{}',
  safety_tips             text[] not null default '{}',
  image_path              text,
  video_path              text,
  media_source            text,
  media_license           text,
  is_published            boolean not null default false,
  archived_at             timestamptz,
  created_by              uuid references public.profiles on delete set null,
  created_at              timestamptz not null default now(),
  updated_at              timestamptz not null default now(),
  search_text             text generated always as
                          (private.normalize_text(name || ' ' || description)) stored,
  -- Ningún archivo multimedia entra sin declarar su licencia.
  constraint media_needs_license check
    ((image_path is null and video_path is null) or media_license is not null)
);
create index exercises_search_idx  on public.exercises using gin (search_text extensions.gin_trgm_ops);
create index exercises_filters_idx on public.exercises (primary_muscle_group_id, type, difficulty)
  where is_published and archived_at is null;

create table public.exercise_secondary_muscles (
  exercise_id     uuid     not null references public.exercises on delete cascade,
  muscle_group_id smallint not null references public.muscle_groups,
  primary key (exercise_id, muscle_group_id)
);
create index on public.exercise_secondary_muscles (muscle_group_id);

create table public.exercise_equipment (
  exercise_id  uuid     not null references public.exercises on delete cascade,
  equipment_id smallint not null references public.equipment,
  primary key (exercise_id, equipment_id)
);
create index on public.exercise_equipment (equipment_id);

create table public.exercise_favorites (
  user_id     uuid not null references public.profiles on delete cascade,
  exercise_id uuid not null references public.exercises on delete cascade,
  created_at  timestamptz not null default now(),
  primary key (user_id, exercise_id)
);
create index on public.exercise_favorites (exercise_id);

create table public.user_equipment (
  user_id      uuid     not null references public.profiles on delete cascade,
  equipment_id smallint not null references public.equipment,
  primary key (user_id, equipment_id)
);

-- Buscador con filtros; ignora mayúsculas y tildes.
create function public.search_exercises(
  p_query text default null, p_muscle text default null, p_equipment text default null,
  p_type public.exercise_type default null, p_difficulty public.experience_level default null,
  p_only_favorites boolean default false, p_limit int default 30, p_offset int default 0)
returns setof public.exercises
language sql stable security invoker set search_path = '' as $$
  select e.* from public.exercises e
  join public.muscle_groups m on m.id = e.primary_muscle_group_id
  where e.is_published and e.archived_at is null
    and (nullif(trim(p_query), '') is null
         or e.search_text like '%' || replace(replace(private.normalize_text(trim(p_query)), '%', '\%'), '_', '\_') || '%')
    and (p_muscle is null or m.slug = p_muscle)
    and (p_type is null or e.type = p_type)
    and (p_difficulty is null or e.difficulty = p_difficulty)
    and (p_equipment is null or exists (
          select 1 from public.exercise_equipment x join public.equipment q on q.id = x.equipment_id
          where x.exercise_id = e.id and q.slug = p_equipment))
    and (not p_only_favorites or exists (
          select 1 from public.exercise_favorites f
          where f.exercise_id = e.id and f.user_id = (select auth.uid())))
  order by e.name, e.id
  limit least(greatest(p_limit, 1), 100) offset greatest(p_offset, 0)
$$;

create function private.audit_exercise() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  perform private.log_action(lower(tg_op), 'exercises', coalesce(new.id, old.id)::text,
    jsonb_build_object('name', coalesce(new.name, old.name)));
  return null;
end $$;
create trigger exercises_audit after insert or update or delete on public.exercises
  for each row execute function private.audit_exercise();
create trigger t_touch before update on public.exercises for each row execute function private.touch_updated_at();
