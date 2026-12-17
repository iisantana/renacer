-- =============================================================================
-- 07 · Agenda sin doble reserva, chat y notificaciones
-- =============================================================================
create table public.trainer_availability (
  id         uuid primary key default gen_random_uuid(),
  trainer_id uuid not null references public.trainer_profiles on delete cascade,
  weekday    smallint not null check (weekday between 1 and 7),
  start_time time not null,
  end_time   time not null,
  check (end_time > start_time),
  unique (trainer_id, weekday, start_time)
);
create table public.trainer_time_off (
  id         uuid primary key default gen_random_uuid(),
  trainer_id uuid not null references public.trainer_profiles on delete cascade,
  starts_at  timestamptz not null,
  ends_at    timestamptz not null,
  check (ends_at > starts_at)
);
create index on public.trainer_time_off (trainer_id, starts_at);

create table public.appointments (
  id            uuid primary key default gen_random_uuid(),
  trainer_id    uuid not null references public.trainer_profiles on delete cascade,
  client_id     uuid not null references public.profiles on delete cascade,
  starts_at     timestamptz not null,
  ends_at       timestamptz not null,
  status        public.appointment_status not null default 'requested',
  client_note   text check (char_length(client_note) <= 500),
  trainer_note  text check (char_length(trainer_note) <= 2000),
  meeting_url   text check (meeting_url ~ '^https://'),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  check (ends_at > starts_at),
  -- PostgreSQL rechaza el cruce de horarios aunque dos personas reserven a la vez.
  constraint appointments_sin_cruce_coach exclude using gist
    (trainer_id with =, tstzrange(starts_at, ends_at) with &&) where (status in ('requested','confirmed')),
  constraint appointments_sin_cruce_cliente exclude using gist
    (client_id with =, tstzrange(starts_at, ends_at) with &&) where (status in ('requested','confirmed'))
);
create index on public.appointments (client_id, starts_at desc);
create index on public.appointments (trainer_id, starts_at);

create table public.conversations (
  id              uuid primary key default gen_random_uuid(),
  trainer_id      uuid not null references public.trainer_profiles on delete cascade,
  client_id       uuid not null references public.profiles on delete cascade,
  last_message_at timestamptz,
  created_at      timestamptz not null default now(),
  unique (trainer_id, client_id)
);
create index on public.conversations (client_id);

create table public.messages (
  id              uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations on delete cascade,
  sender_id       uuid references public.profiles on delete set null,
  kind            public.message_kind not null default 'text',
  body            text not null check (char_length(body) between 1 and 4000),
  read_at         timestamptz,
  created_at      timestamptz not null default now()
);
create index on public.messages (conversation_id, created_at desc);

create table public.notifications (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references public.profiles on delete cascade,
  type         public.notification_type not null,
  title        text not null,
  body         text not null default '',
  data         jsonb not null default '{}',
  read_at      timestamptz,
  push_sent_at timestamptz,
  created_at   timestamptz not null default now()
);
create index on public.notifications (user_id, created_at desc);
create index notifications_por_enviar_idx on public.notifications (created_at) where push_sent_at is null;

create table public.push_tokens (
  token      text primary key,
  user_id    uuid not null references public.profiles on delete cascade,
  updated_at timestamptz not null default now()
);
create index on public.push_tokens (user_id);

create trigger t_touch before update on public.appointments for each row execute function private.touch_updated_at();

-- ---------- Reservas ----------
create function private.slot_is_available(p_trainer uuid, p_start timestamptz, p_end timestamptz) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.trainer_profiles t join public.trainer_availability a on a.trainer_id = t.id
    where t.id = p_trainer and t.is_active
      and a.weekday = extract(isodow from p_start at time zone t.timezone)
      and (p_start at time zone t.timezone)::date = (p_end at time zone t.timezone)::date
      and (p_start at time zone t.timezone)::time >= a.start_time
      and (p_end   at time zone t.timezone)::time <= a.end_time)
  and not exists (
    select 1 from public.trainer_time_off o where o.trainer_id = p_trainer
      and o.starts_at < p_end and o.ends_at > p_start)
$$;

create function public.request_appointment(p_trainer_id uuid, p_starts_at timestamptz, p_note text default null)
returns uuid language plpgsql security definer set search_path = '' as $$
declare me uuid := (select auth.uid()); sub record; p_end timestamptz; used int; new_id uuid;
begin
  if not private.are_linked(p_trainer_id, me) then
    raise exception 'client_not_linked' using errcode = '42501';
  end if;
  -- Bloquea la suscripción para que dos solicitudes simultáneas no excedan el cupo.
  select s.current_period_start, s.current_period_end, p.sessions_per_period into sub
  from public.subscriptions s join public.subscription_plans p on p.id = s.plan_id
  where s.user_id = me and s.status = 'active' and s.current_period_end > now() for update of s;
  if not found or sub.sessions_per_period = 0 then
    raise exception 'plan_without_sessions' using errcode = '42501';
  end if;
  if p_starts_at <= now() then raise exception 'slot_in_past' using errcode = '22023'; end if;
  if p_starts_at >= sub.current_period_end then
    raise exception 'slot_after_subscription' using errcode = '22023';
  end if;
  select p_starts_at + make_interval(mins => session_minutes) into p_end
  from public.trainer_profiles where id = p_trainer_id;
  if not private.slot_is_available(p_trainer_id, p_starts_at, p_end) then
    raise exception 'slot_not_available' using errcode = '22023';
  end if;
  select count(*) into used from public.appointments
  where client_id = me and status in ('requested','confirmed','completed','no_show')
    and starts_at >= sub.current_period_start and starts_at < sub.current_period_end;
  if used >= sub.sessions_per_period then
    raise exception 'session_quota_reached' using errcode = '42501';
  end if;
  insert into public.appointments (trainer_id, client_id, starts_at, ends_at, client_note)
  values (p_trainer_id, me, p_starts_at, p_end, p_note) returning id into new_id;
  return new_id;
end $$;

create function public.set_appointment_status(p_id uuid, p_status public.appointment_status, p_note text default null)
returns void language plpgsql security definer set search_path = '' as $$
declare a public.appointments; me uuid := (select auth.uid()); ok boolean;
begin
  select * into a from public.appointments where id = p_id and me in (trainer_id, client_id) for update;
  if not found then raise exception 'appointment_not_found' using errcode = 'P0002'; end if;
  ok := case
    when me = a.client_id then p_status = 'cancelled' and a.status in ('requested','confirmed')
    when a.status = 'requested' then p_status in ('confirmed','rejected','cancelled')
    when a.status = 'confirmed' then p_status = 'cancelled'
         or (p_status in ('completed','no_show') and a.starts_at <= now())
    else false end;
  if not ok then raise exception 'invalid_transition' using errcode = '22023'; end if;
  update public.appointments set status = p_status,
    trainer_note = case when me = a.trainer_id then coalesce(p_note, trainer_note) else trainer_note end
  where id = p_id;
end $$;

-- La coach mueve una sesión; la restricción de exclusión vuelve a validar el cruce.
create function public.reschedule_appointment(p_id uuid, p_starts_at timestamptz) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if p_starts_at <= now() then raise exception 'slot_in_past' using errcode = '22023'; end if;
  update public.appointments set starts_at = p_starts_at, ends_at = p_starts_at + (ends_at - starts_at)
  where id = p_id and trainer_id = (select auth.uid()) and status in ('requested','confirmed');
  if not found then raise exception 'appointment_not_found' using errcode = 'P0002'; end if;
end $$;

-- ---------- Chat ----------
create function private.in_conversation(cid uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.conversations
                 where id = cid and (select auth.uid()) in (trainer_id, client_id))
$$;
-- Leer el historial siempre; escribir exige vínculo activo y plan con chat vigente.
create function private.can_write_message(cid uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.conversations c
    where c.id = cid and (select auth.uid()) in (c.trainer_id, c.client_id)
      and private.are_linked(c.trainer_id, c.client_id)
      and coalesce((private.active_plan(c.client_id)).includes_chat, false))
$$;

-- ---------- Avisos generados por el servidor ----------
create function private.notify(p_user uuid, p_type public.notification_type, p_title text, p_body text, p_data jsonb)
returns void language sql security definer set search_path = '' as $$
  insert into public.notifications (user_id, type, title, body, data)
  select p_user, p_type, p_title, left(p_body, 180), p_data where p_user is not null
$$;

create function private.on_version_published() returns trigger
language plpgsql security definer set search_path = '' as $$
declare r public.routines;
begin
  select * into r from public.routines where id = new.routine_id;
  if r.kind = 'assigned' then
    perform private.notify(r.owner_id, 'routine_updated',
      case when new.version_number = 1 then 'Tienes una rutina nueva' else 'Tu coach modificó tu rutina' end,
      r.title, jsonb_build_object('routine_id', r.id));
  end if;
  return null;
end $$;
create trigger notify_published after update of status on public.routine_versions
  for each row when (new.status = 'published' and old.status = 'draft')
  execute function private.on_version_published();

create function private.on_appointment() returns trigger
language plpgsql security definer set search_path = '' as $$
declare me uuid := (select auth.uid()); fecha text;
begin
  if tg_op = 'UPDATE' and new.status = old.status and new.starts_at = old.starts_at then return null; end if;
  select to_char(new.starts_at at time zone timezone, 'DD/MM HH24:MI') into fecha
  from public.trainer_profiles where id = new.trainer_id;
  perform private.notify(
    case when me = new.client_id then new.trainer_id else new.client_id end,
    'appointment_update',
    case when tg_op = 'INSERT' then 'Nueva solicitud de sesión'
         when new.status = old.status then 'Tu sesión cambió de horario'
         else case new.status
           when 'confirmed' then 'Tu sesión fue confirmada'
           when 'rejected'  then 'Tu solicitud de sesión fue rechazada'
           when 'cancelled' then 'Se canceló una sesión'
           when 'completed' then 'Sesión registrada como realizada'
           else 'Sesión registrada como inasistencia' end end,
    fecha, jsonb_build_object('appointment_id', new.id));
  return null;
end $$;
create trigger notify_appointment after insert or update on public.appointments
  for each row execute function private.on_appointment();

create function private.on_feedback() returns trigger
language plpgsql security definer set search_path = '' as $$
declare target uuid;
begin
  select user_id into target from public.workouts where id = new.workout_id;
  if target is distinct from new.author_id then
    perform private.notify(target, 'new_feedback', 'Tienes una nueva observación', new.body,
                           jsonb_build_object('workout_id', new.workout_id));
  end if;
  return null;
end $$;
create trigger notify_feedback after insert on public.workout_feedback
  for each row execute function private.on_feedback();

create function private.on_message() returns trigger
language plpgsql security definer set search_path = '' as $$
declare c public.conversations;
begin
  update public.conversations set last_message_at = new.created_at where id = new.conversation_id returning * into c;
  -- El contenido no viaja en el aviso: podría verse en la pantalla bloqueada.
  perform private.notify(case when new.sender_id = c.client_id then c.trainer_id else c.client_id end,
    'new_message', 'Tienes un mensaje nuevo', '', jsonb_build_object('conversation_id', c.id));
  return null;
end $$;
create trigger notify_message after insert on public.messages
  for each row execute function private.on_message();

do $$ begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table public.messages, public.notifications;
  end if;
end $$;
