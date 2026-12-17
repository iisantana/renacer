-- =============================================================================
-- 04 · Rutinas con versiones inmutables
--     routines → routine_versions → routine_days → routine_exercises
--     Editar = clonar la versión vigente como borrador y publicarla. Lo ya
--     entrenado sigue apuntando a la versión con la que se entrenó.
-- =============================================================================
create table public.routines (
  id                 uuid primary key default gen_random_uuid(),
  kind               public.routine_kind not null default 'personal',
  owner_id           uuid references public.profiles on delete cascade,
  trainer_id         uuid references public.trainer_profiles on delete set null,
  title              text not null check (char_length(title) between 1 and 120),
  description        text not null default '' check (char_length(description) <= 2000),
  goal               public.fitness_goal,
  level              public.experience_level,
  estimated_minutes  smallint check (estimated_minutes between 5 and 300),
  starts_on          date,
  ends_on            date,
  current_version_id uuid,
  source_routine_id  uuid references public.routines on delete set null,
  archived_at        timestamptz,
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now(),
  check (ends_on is null or starts_on is null or ends_on >= starts_on),
  check ((kind = 'suggested') = (owner_id is null)),
  check (kind <> 'template' or trainer_id = owner_id)
);
create index on public.routines (owner_id) where archived_at is null;
create index on public.routines (trainer_id) where archived_at is null;
create index on public.routines (source_routine_id);

create table public.routine_versions (
  id             uuid primary key default gen_random_uuid(),
  routine_id     uuid not null references public.routines on delete cascade,
  version_number integer not null check (version_number > 0),
  status         public.version_status not null default 'draft',
  change_notes   text check (char_length(change_notes) <= 1000),
  created_by     uuid references public.profiles on delete set null,
  published_at   timestamptz,
  created_at     timestamptz not null default now(),
  unique (routine_id, version_number),
  unique (routine_id, id)
);
create unique index routine_versions_un_borrador_uq
  on public.routine_versions (routine_id) where status = 'draft';

-- La FK compuesta impide apuntar a una versión de otra rutina.
alter table public.routines add constraint routines_current_version_fk
  foreign key (id, current_version_id) references public.routine_versions (routine_id, id)
  on delete set null (current_version_id) deferrable initially deferred;

create table public.routine_days (
  id                 uuid primary key default gen_random_uuid(),
  routine_version_id uuid not null references public.routine_versions on delete cascade,
  position           smallint not null check (position > 0),
  name               text not null check (char_length(name) between 1 and 80),
  weekday            smallint check (weekday between 1 and 7),
  notes              text check (char_length(notes) <= 1000),
  unique (routine_version_id, position) deferrable initially immediate
);

create table public.routine_exercises (
  id                  uuid primary key default gen_random_uuid(),
  routine_day_id      uuid not null references public.routine_days on delete cascade,
  exercise_id         uuid not null references public.exercises on delete restrict,
  position            smallint not null check (position > 0),
  target_sets         smallint not null default 3 check (target_sets between 1 and 20),
  reps_min            smallint check (reps_min between 1 and 200),
  reps_max            smallint check (reps_max between 1 and 200),
  target_seconds      integer check (target_seconds between 1 and 14400),
  rest_seconds        smallint not null default 90 check (rest_seconds between 0 and 900),
  suggested_weight_kg numeric(6,2) check (suggested_weight_kg between 0 and 1000),
  instructions        text check (char_length(instructions) <= 1000),
  video_path          text,
  unique (routine_day_id, position) deferrable initially immediate,
  check (reps_max is null or reps_min is null or reps_max >= reps_min),
  check (reps_min is not null or target_seconds is not null)
);
create index on public.routine_exercises (exercise_id);

-- ---------- Autorización ----------
create function private.can_edit_routine(rid uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.routines r where r.id = rid and case r.kind
      when 'personal'  then r.owner_id = (select auth.uid())
      when 'template'  then r.owner_id = (select auth.uid())
      when 'assigned'  then r.trainer_id = (select auth.uid()) and private.is_trainer_of(r.owner_id)
      when 'suggested' then private.has_role('admin')
    end)
$$;

create function private.can_view_routine(rid uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.routines r where r.id = rid and (
      r.owner_id = (select auth.uid())
      or (r.kind = 'suggested' and r.archived_at is null and r.current_version_id is not null)
      or (r.kind in ('personal','assigned') and private.is_trainer_of(r.owner_id))
      or private.can_edit_routine(r.id)))
$$;

-- Los borradores solo los ve quien puede editarlos.
create function private.can_view_version(vid uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.routine_versions v where v.id = vid
      and ((v.status = 'published' and private.can_view_routine(v.routine_id))
           or private.can_edit_routine(v.routine_id)))
$$;
create function private.can_edit_version(vid uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.routine_versions v where v.id = vid
      and v.status = 'draft' and private.can_edit_routine(v.routine_id))
$$;
create function private.day_version(did uuid) returns uuid
language sql stable security definer set search_path = '' as $$
  select routine_version_id from public.routine_days where id = did
$$;

-- ---------- Inmutabilidad de lo publicado (aplica incluso a service_role) ----------
-- En un borrado en cascada el padre ya no existe, por lo que sí se permite.
create function private.guard_published() returns trigger
language plpgsql security definer set search_path = '' as $$
declare vid uuid;
begin
  if tg_table_name = 'routine_days' then
    vid := case when tg_op = 'INSERT' then new.routine_version_id else old.routine_version_id end;
  else
    vid := private.day_version(case when tg_op = 'INSERT' then new.routine_day_id else old.routine_day_id end);
  end if;
  if exists (select 1 from public.routine_versions where id = vid and status = 'published') then
    raise exception 'published_version_is_immutable' using errcode = '55000';
  end if;
  return case when tg_op = 'DELETE' then old else new end;
end $$;
create trigger routine_days_guard before insert or update or delete on public.routine_days
  for each row execute function private.guard_published();
create trigger routine_exercises_guard before insert or update or delete on public.routine_exercises
  for each row execute function private.guard_published();

create function private.guard_version() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if old.status = 'published' then
    if tg_op = 'DELETE' then
      if exists (select 1 from public.routines where id = old.routine_id) then
        raise exception 'published_version_is_immutable' using errcode = '55000';
      end if;
      return old;
    end if;
    -- Única excepción: created_by pasa a null al eliminar esa cuenta.
    if (to_jsonb(new) - 'created_by') is distinct from (to_jsonb(old) - 'created_by') then
      raise exception 'published_version_is_immutable' using errcode = '55000';
    end if;
  end if;
  return case when tg_op = 'DELETE' then old else new end;
end $$;
create trigger routine_versions_guard before update or delete on public.routine_versions
  for each row execute function private.guard_version();

-- El dueño y la coach de una rutina no cambian desde la app.
create function private.guard_routine() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if not private.is_backend()
     and (new.owner_id, new.trainer_id, new.kind) is distinct from (old.owner_id, old.trainer_id, old.kind) then
    raise exception 'routine_ownership_immutable' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger routines_guard before update on public.routines
  for each row execute function private.guard_routine();
create trigger t_touch before update on public.routines for each row execute function private.touch_updated_at();

-- ---------- Operaciones ----------
create function private.clone_version_content(from_version uuid, to_version uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare d record; new_day uuid;
begin
  for d in select * from public.routine_days where routine_version_id = from_version order by position loop
    insert into public.routine_days (routine_version_id, position, name, weekday, notes)
    values (to_version, d.position, d.name, d.weekday, d.notes) returning id into new_day;
    insert into public.routine_exercises (routine_day_id, exercise_id, position, target_sets, reps_min,
      reps_max, target_seconds, rest_seconds, suggested_weight_kg, instructions, video_path)
    select new_day, exercise_id, position, target_sets, reps_min, reps_max, target_seconds,
      rest_seconds, suggested_weight_kg, instructions, video_path
    from public.routine_exercises where routine_day_id = d.id;
  end loop;
end $$;

-- Devuelve el borrador existente o crea uno a partir de la versión vigente.
create function public.start_routine_draft(p_routine_id uuid) returns uuid
language plpgsql security definer set search_path = '' as $$
declare draft uuid; cur uuid;
begin
  if not private.can_edit_routine(p_routine_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select current_version_id into cur from public.routines where id = p_routine_id for update;
  select id into draft from public.routine_versions where routine_id = p_routine_id and status = 'draft';
  if draft is not null then return draft; end if;
  insert into public.routine_versions (routine_id, version_number, created_by)
  select p_routine_id, coalesce(max(version_number), 0) + 1, (select auth.uid())
  from public.routine_versions where routine_id = p_routine_id
  returning id into draft;
  if cur is not null then perform private.clone_version_content(cur, draft); end if;
  return draft;
end $$;

create function public.publish_routine(p_routine_id uuid, p_change_notes text default null) returns uuid
language plpgsql security definer set search_path = '' as $$
declare draft uuid;
begin
  if not private.can_edit_routine(p_routine_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  perform 1 from public.routines where id = p_routine_id for update;
  select id into draft from public.routine_versions where routine_id = p_routine_id and status = 'draft';
  if draft is null then raise exception 'no_draft' using errcode = 'P0002'; end if;
  if not exists (select 1 from public.routine_days where routine_version_id = draft)
     or exists (select 1 from public.routine_days d where d.routine_version_id = draft
                and not exists (select 1 from public.routine_exercises x where x.routine_day_id = d.id)) then
    raise exception 'routine_has_empty_days' using errcode = '23514';
  end if;
  update public.routine_versions
     set status = 'published', published_at = now(), change_notes = coalesce(p_change_notes, change_notes)
   where id = draft;
  update public.routines set current_version_id = draft where id = p_routine_id;
  perform private.log_action('publish', 'routines', p_routine_id::text, jsonb_build_object('version_id', draft));
  return draft;
end $$;

-- Copiar una sugerida, duplicar una propia o asignar una plantilla a un cliente.
create function public.copy_routine(p_source uuid, p_client_id uuid default null, p_title text default null)
returns uuid language plpgsql security definer set search_path = '' as $$
declare src public.routines; rid uuid; vid uuid; me uuid := (select auth.uid());
begin
  if me is null or not private.can_view_routine(p_source) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if p_client_id is not null and not private.is_trainer_of(p_client_id) then
    raise exception 'client_not_linked' using errcode = '42501';
  end if;
  select * into src from public.routines where id = p_source;
  if src.current_version_id is null then raise exception 'source_not_published' using errcode = 'P0002'; end if;
  insert into public.routines (kind, owner_id, trainer_id, title, description, goal, level,
                               estimated_minutes, source_routine_id)
  values (
    case when p_client_id is not null then 'assigned'
         when src.kind = 'template' then 'template' else 'personal' end::public.routine_kind,
    coalesce(p_client_id, me),
    case when p_client_id is not null or src.kind = 'template' then me end,
    coalesce(nullif(trim(p_title), ''), src.title), src.description, src.goal, src.level,
    src.estimated_minutes, src.id)
  returning id into rid;
  insert into public.routine_versions (routine_id, version_number, created_by) values (rid, 1, me)
  returning id into vid;
  perform private.clone_version_content(src.current_version_id, vid);
  -- Una copia personal queda lista para entrenar; una asignada espera revisión de la coach.
  if p_client_id is null then perform public.publish_routine(rid); end if;
  return rid;
end $$;
