-- =============================================================================
-- 11 · Guías de la coach (alimentación saludable, hábitos, recuperación…)
--     La coach escribe guías y elige quién las ve: todos sus clientes, solo los
--     que tienen un plan con guías vigente, o clientes elegidos uno a uno.
-- =============================================================================
create type public.guide_category as enum ('nutrition','training','recovery','habits','other');
create type public.guide_audience as enum ('linked','paid','selected');
alter type public.notification_type add value if not exists 'new_guide';

alter table public.subscription_plans add column includes_guides boolean not null default false;
alter table public.user_preferences add column notify_guides boolean not null default true;

create table public.coach_guides (
  id              uuid primary key default gen_random_uuid(),
  trainer_id      uuid not null references public.trainer_profiles on delete cascade,
  title           text not null check (char_length(title) between 2 and 140),
  summary         text not null default '' check (char_length(summary) <= 300),
  body            text not null default '' check (char_length(body) <= 20000),
  category        public.guide_category not null default 'nutrition',
  audience        public.guide_audience not null default 'paid',
  cover_path      text check (split_part(cover_path, '/', 1) = trainer_id::text),
  attachment_path text check (split_part(attachment_path, '/', 1) = trainer_id::text),
  published_at    timestamptz,
  archived_at     timestamptz,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  check (published_at is null or char_length(body) > 0 or attachment_path is not null)
);
create index coach_guides_lista_idx on public.coach_guides (trainer_id, published_at desc) where archived_at is null;
comment on table public.coach_guides is
  'Orientación general de la coach. Un plan de alimentación individual corresponde a un profesional de nutrición.';

create table public.coach_guide_recipients (
  guide_id   uuid not null references public.coach_guides on delete cascade,
  client_id  uuid not null references public.profiles on delete cascade,
  created_at timestamptz not null default now(),
  primary key (guide_id, client_id)
);
create index on public.coach_guide_recipients (client_id);

create trigger t_touch before update on public.coach_guides for each row execute function private.touch_updated_at();

-- ---------- Autorización ----------
create function private.owns_guide(gid uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.coach_guides where id = gid and trainer_id = (select auth.uid()))
$$;

create function private.can_view_guide(gid uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.coach_guides g
    where g.id = gid and g.published_at is not null and g.archived_at is null
      and private.are_linked(g.trainer_id, (select auth.uid()))
      and case g.audience
        when 'linked'   then true
        when 'paid'     then coalesce((private.active_plan((select auth.uid()))).includes_guides, false)
        when 'selected' then exists (select 1 from public.coach_guide_recipients r
                                     where r.guide_id = g.id and r.client_id = (select auth.uid()))
      end)
$$;

create function private.can_view_guide_file(path text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.coach_guides g
                 where path in (g.cover_path, g.attachment_path) and private.can_view_guide(g.id))
$$;

-- Clientes que pueden leer una guía; sirve para avisarles al publicarla.
create function private.guide_readers(gid uuid) returns setof uuid
language sql stable security definer set search_path = '' as $$
  select tc.client_id
  from public.coach_guides g
  join public.trainer_clients tc on tc.trainer_id = g.trainer_id and tc.status = 'active'
  where g.id = gid and case g.audience
    when 'linked'   then true
    when 'paid'     then coalesce((private.active_plan(tc.client_id)).includes_guides, false)
    when 'selected' then exists (select 1 from public.coach_guide_recipients r
                                 where r.guide_id = g.id and r.client_id = tc.client_id)
  end
$$;

-- ---------- Avisos ----------
create function private.on_guide_published() returns trigger
language plpgsql security definer set search_path = '' as $$
declare reader uuid;
begin
  if new.published_at is not null and new.archived_at is null
     and (tg_op = 'INSERT' or old.published_at is null) then
    for reader in select private.guide_readers(new.id) loop
      perform private.notify(reader, 'new_guide', 'Tu coach publicó una guía', new.title,
                             jsonb_build_object('guide_id', new.id));
    end loop;
  end if;
  return null;
end $$;
create trigger notify_guide after insert or update of published_at on public.coach_guides
  for each row execute function private.on_guide_published();

-- Agregar una clienta a una guía ya publicada también le avisa.
create function private.on_guide_recipient() returns trigger
language plpgsql security definer set search_path = '' as $$
declare g public.coach_guides;
begin
  select * into g from public.coach_guides where id = new.guide_id;
  if g.published_at is not null and g.archived_at is null and g.audience = 'selected'
     and private.are_linked(g.trainer_id, new.client_id) then
    perform private.notify(new.client_id, 'new_guide', 'Tu coach publicó una guía', g.title,
                           jsonb_build_object('guide_id', g.id));
  end if;
  return null;
end $$;
create trigger notify_guide_recipient after insert on public.coach_guide_recipients
  for each row execute function private.on_guide_recipient();

-- El nivel del plan ahora informa también si incluye guías.
create or replace function public.my_entitlements() returns jsonb
language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'tier', coalesce(p.tier, 'free'), 'plan_name', p.name,
    'custom_routine', coalesce(p.includes_custom_routine, false),
    'chat', coalesce(p.includes_chat, false),
    'guides', coalesce(p.includes_guides, false),
    'sessions_per_period', coalesce(p.sessions_per_period, 0),
    'expires_at', (select s.current_period_end from public.subscriptions s
                   where s.user_id = (select auth.uid()) and s.status = 'active' and s.current_period_end > now()))
  from (select 1) one left join lateral private.active_plan((select auth.uid())) p on true
$$;

-- ---------- Privilegios y RLS ----------
alter table public.coach_guides enable row level security;
alter table public.coach_guide_recipients enable row level security;
revoke all on public.coach_guides, public.coach_guide_recipients from anon, authenticated;
revoke all on function private.owns_guide(uuid), private.can_view_guide(uuid), private.can_view_guide_file(text),
  private.guide_readers(uuid), private.on_guide_published(), private.on_guide_recipient() from public, anon, authenticated;
revoke all on function public.my_entitlements() from public, anon;
grant all on public.coach_guides, public.coach_guide_recipients to service_role;
grant execute on function private.owns_guide(uuid), private.can_view_guide(uuid), private.can_view_guide_file(text),
  private.guide_readers(uuid), private.on_guide_published(), private.on_guide_recipient() to service_role;
grant execute on function private.owns_guide(uuid), private.can_view_guide(uuid), private.can_view_guide_file(text)
  to authenticated;
grant execute on function public.my_entitlements() to authenticated;
grant update (notify_guides) on public.user_preferences to authenticated;

grant select, delete on public.coach_guides to authenticated;
grant insert (id, trainer_id, title, summary, body, category, audience, cover_path, attachment_path, published_at),
      update (title, summary, body, category, audience, cover_path, attachment_path, published_at, archived_at)
  on public.coach_guides to authenticated;
create policy leer on public.coach_guides for select to authenticated
  using (trainer_id = (select auth.uid()) or private.can_view_guide(id));
create policy coach on public.coach_guides for all to authenticated
  using (trainer_id = (select auth.uid()) and private.has_role('trainer'))
  with check (trainer_id = (select auth.uid()) and private.has_role('trainer'));

grant select, insert (guide_id, client_id), delete on public.coach_guide_recipients to authenticated;
create policy leer on public.coach_guide_recipients for select to authenticated
  using (client_id = (select auth.uid()) or private.owns_guide(guide_id));
create policy coach on public.coach_guide_recipients for all to authenticated
  using (private.owns_guide(guide_id))
  with check (private.owns_guide(guide_id) and private.is_trainer_of(client_id));

-- ---------- Archivos: portada (imagen) y adjunto (PDF) ----------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values
  ('coach-guides', 'coach-guides', false, 20971520, array['image/jpeg','image/png','image/webp','application/pdf'])
on conflict (id) do nothing;
create policy renacer_guias_coach on storage.objects for all to authenticated
  using (bucket_id = 'coach-guides' and (storage.foldername(name))[1] = (select auth.uid())::text and private.has_role('trainer'))
  with check (bucket_id = 'coach-guides' and (storage.foldername(name))[1] = (select auth.uid())::text and private.has_role('trainer'));
create policy renacer_guias_cliente on storage.objects for select to authenticated
  using (bucket_id = 'coach-guides' and private.can_view_guide_file(name));
