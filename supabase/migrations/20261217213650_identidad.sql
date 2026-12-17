-- =============================================================================
-- 02 · Identidad, roles, perfiles, consentimientos y vínculo coach–cliente
-- =============================================================================
create table public.roles (
  code        text primary key check (code ~ '^[a-z_]+$'),
  description text not null
);
insert into public.roles values
  ('user',    'Persona que entrena (gratuita o Premium, según su suscripción)'),
  ('trainer', 'Coach: accede solo a sus clientes vinculados'),
  ('admin',   'Administra catálogo, planes y configuración global');

create table public.profiles (
  id                      uuid primary key references auth.users on delete cascade,
  full_name               text not null default '' check (char_length(full_name) <= 120),
  avatar_path             text,
  birth_date              date,
  sex                     text check (sex in ('female','male','other','undisclosed')),
  height_cm               numeric(5,1) check (height_cm between 80 and 260),
  goal                    public.fitness_goal,
  experience_level        public.experience_level,
  available_weekdays      smallint[] not null default '{}'
                          check (available_weekdays <@ array[1,2,3,4,5,6,7]::smallint[]),
  training_preferences    text check (char_length(training_preferences) <= 1000),
  onboarding_completed_at timestamptz,
  created_at              timestamptz not null default now(),
  updated_at              timestamptz not null default now()
);
comment on column public.profiles.birth_date is
  'Se guarda la fecha y no la edad: la edad cambia sola. Los pesos viven en body_measurements.';
comment on column public.profiles.available_weekdays is 'ISO: 1 = lunes … 7 = domingo';

-- Separada de profiles: el usuario edita su perfil, jamás su rol.
create table public.user_roles (
  user_id    uuid not null references public.profiles on delete cascade,
  role       text not null references public.roles,
  granted_at timestamptz not null default now(),
  primary key (user_id, role)
);

create table public.user_preferences (
  user_id                uuid primary key references public.profiles on delete cascade,
  theme                  text not null default 'system' check (theme in ('system','light','dark')),
  default_rest_seconds   smallint not null default 90 check (default_rest_seconds between 0 and 900),
  notify_workouts        boolean not null default true,
  notify_routine_changes boolean not null default true,
  notify_appointments    boolean not null default true,
  notify_messages        boolean not null default true,
  notify_subscription    boolean not null default true,
  notify_progress        boolean not null default true,
  updated_at             timestamptz not null default now()
);

-- Registro histórico: retirar un consentimiento completa revoked_at, no borra.
create table public.user_consents (
  id             bigint generated always as identity primary key,
  user_id        uuid not null references public.profiles on delete cascade,
  consent        public.consent_type not null,
  policy_version text not null,
  granted_at     timestamptz not null default now(),
  revoked_at     timestamptz
);
create unique index user_consents_vigente_uq
  on public.user_consents (user_id, consent) where revoked_at is null;

create table public.trainer_profiles (
  id              uuid primary key references public.profiles on delete cascade,
  display_name    text not null check (char_length(display_name) between 2 and 80),
  bio             text check (char_length(bio) <= 2000),
  specialties     text[] not null default '{}',
  avatar_path     text,
  timezone        text not null default 'America/Santiago',
  session_minutes smallint not null default 60 check (session_minutes between 15 and 180),
  is_active       boolean not null default true,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);

create table public.trainer_clients (
  id           uuid primary key default gen_random_uuid(),
  trainer_id   uuid not null references public.trainer_profiles on delete cascade,
  client_id    uuid not null references public.profiles on delete cascade,
  status       public.link_status not null default 'pending',
  client_label text check (char_length(client_label) <= 120),
  started_at   timestamptz,
  ended_at     timestamptz,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  check (trainer_id <> client_id)
);
create unique index trainer_clients_vigente_uq
  on public.trainer_clients (trainer_id, client_id) where status <> 'ended';
create index trainer_clients_client_idx on public.trainer_clients (client_id, status);

create table public.audit_log (
  id          bigint generated always as identity primary key,
  actor_id    uuid references public.profiles on delete set null,
  action      text not null,
  entity      text not null,
  entity_id   text,
  metadata    jsonb not null default '{}',
  created_at  timestamptz not null default now()
);
create index audit_log_entity_idx on public.audit_log (entity, entity_id, created_at desc);

-- ---------- Funciones de autorización usadas por las políticas RLS ----------
create function private.has_role(wanted text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.user_roles
                 where user_id = (select auth.uid()) and role = wanted)
$$;

create function private.is_trainer_of(client uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.trainer_clients
                 where trainer_id = (select auth.uid()) and client_id = client and status = 'active')
$$;

create function private.are_linked(trainer uuid, client uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.trainer_clients
                 where trainer_id = trainer and client_id = client and status = 'active')
$$;

create function private.can_view_user(target uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select target = (select auth.uid()) or private.is_trainer_of(target)
$$;

create function private.log_action(p_action text, p_entity text, p_id text, p_meta jsonb default '{}')
returns void language sql security definer set search_path = '' as $$
  insert into public.audit_log (actor_id, action, entity, entity_id, metadata)
  values ((select auth.uid()), p_action, p_entity, p_id, coalesce(p_meta, '{}'))
$$;

-- Rol del cliente de la API ('service_role' en Edge Functions; null en SQL directo)
create function private.is_backend() returns boolean
language sql stable set search_path = '' as $$
  select coalesce(nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'role', 'service_role')
         = 'service_role'
$$;

-- ---------- Disparadores ----------
create function private.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  -- El nombre es lo único que se acepta del cliente. El rol siempre nace en 'user'.
  insert into public.profiles (id, full_name)
  values (new.id, left(coalesce(new.raw_user_meta_data ->> 'full_name', ''), 120));
  insert into public.user_roles (user_id, role) values (new.id, 'user');
  insert into public.user_preferences (user_id) values (new.id);
  -- Con confirmación por correo aún no hay sesión, así que lo aceptado en el
  -- formulario de registro llega como metadata y se deja constancia aquí.
  if new.raw_user_meta_data ->> 'policy_version' ~ '^[0-9]{4}-[0-9]{2}$' then
    insert into public.user_consents (user_id, consent, policy_version)
    select new.id, c, new.raw_user_meta_data ->> 'policy_version'
    from unnest(array['terms','personal_data']::public.consent_type[]) c;
  end if;
  return new;
end $$;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function private.handle_new_user();

create function private.check_adult() returns trigger
language plpgsql set search_path = '' as $$
begin
  if new.birth_date is not null
     and new.birth_date > (current_date - interval '18 years')::date then
    raise exception 'age_restricted' using errcode = '23514',
      hint = 'La aplicación es para mayores de 18 años.';
  end if;
  return new;
end $$;
create trigger profiles_adult before insert or update of birth_date on public.profiles
  for each row execute function private.check_adult();

-- Solo el cliente puede aceptar el vínculo; la coach puede pausarlo o terminarlo.
create function private.guard_trainer_client() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if not private.is_backend() then
    if tg_op = 'INSERT' and new.status <> 'pending' then
      raise exception 'link_must_start_pending' using errcode = '42501';
    end if;
    if tg_op = 'UPDATE' then
      if (new.trainer_id, new.client_id) is distinct from (old.trainer_id, old.client_id) then
        raise exception 'link_parties_immutable' using errcode = '42501';
      end if;
      if old.status = 'ended' then
        raise exception 'link_already_ended' using errcode = '42501';
      end if;
      if old.status = 'pending' and new.status in ('active','paused')
         and (select auth.uid()) <> old.client_id then
        raise exception 'only_client_accepts_link' using errcode = '42501';
      end if;
    end if;
  end if;
  if new.status = 'active' then new.started_at := coalesce(new.started_at, now()); end if;
  if new.status = 'ended'  then new.ended_at   := coalesce(new.ended_at, now());   end if;
  if tg_op = 'INSERT' or new.status is distinct from old.status then
    perform private.log_action('link_' || new.status, 'trainer_clients', new.id::text,
      jsonb_build_object('trainer_id', new.trainer_id, 'client_id', new.client_id));
  end if;
  return new;
end $$;
create trigger trainer_clients_guard before insert or update on public.trainer_clients
  for each row execute function private.guard_trainer_client();

create trigger t_touch before update on public.profiles         for each row execute function private.touch_updated_at();
create trigger t_touch before update on public.user_preferences for each row execute function private.touch_updated_at();
create trigger t_touch before update on public.trainer_profiles for each row execute function private.touch_updated_at();
create trigger t_touch before update on public.trainer_clients  for each row execute function private.touch_updated_at();
