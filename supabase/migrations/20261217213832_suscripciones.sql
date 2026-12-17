-- =============================================================================
-- 06 · Planes, suscripciones y pagos
--     El teléfono solo LEE estas tablas. Escribe el backend (service_role) tras
--     validar la compra con Google Play o Mercado Pago.
-- =============================================================================
create table public.subscription_plans (
  id                        uuid primary key default gen_random_uuid(),
  code                      text not null unique check (code ~ '^[a-z0-9_]+$'),
  tier                      public.plan_tier not null,
  name                      text not null,
  description               text not null default '',
  benefits                  text[] not null default '{}',
  price_clp                 integer not null check (price_clp >= 0),
  period_months             smallint check (period_months between 1 and 12),
  provider                  public.payment_provider,
  provider_product_id       text,
  includes_custom_routine   boolean not null default false,
  includes_chat             boolean not null default false,
  sessions_per_period       smallint not null default 0 check (sessions_per_period between 0 and 60),
  is_active                 boolean not null default false,
  position                  smallint not null default 0,
  created_at                timestamptz not null default now(),
  updated_at                timestamptz not null default now(),
  check ((tier = 'free') = (price_clp = 0)),
  check (tier = 'free' or (period_months is not null and provider is not null)),
  unique (provider, provider_product_id)
);

create table public.subscriptions (
  id                       uuid primary key default gen_random_uuid(),
  user_id                  uuid references public.profiles on delete set null,
  trainer_id               uuid references public.trainer_profiles on delete set null,
  plan_id                  uuid not null references public.subscription_plans on delete restrict,
  status                   public.subscription_status not null default 'pending',
  provider                 public.payment_provider not null,
  provider_subscription_id text,
  price_clp                integer not null check (price_clp >= 0), -- precio pactado al contratar
  current_period_start     timestamptz,
  current_period_end       timestamptz,
  cancel_at_period_end     boolean not null default false,
  created_at               timestamptz not null default now(),
  updated_at               timestamptz not null default now(),
  check (current_period_end is null or current_period_end > current_period_start),
  check (status <> 'active' or current_period_end is not null),
  unique (provider, provider_subscription_id)
);
create unique index subscriptions_una_vigente_uq
  on public.subscriptions (user_id) where status in ('active','past_due','suspended');
create index on public.subscriptions (trainer_id, status);
create index on public.subscriptions (plan_id);
create index subscriptions_vencimiento_idx on public.subscriptions (current_period_end) where status = 'active';

create table public.payments (
  id                  uuid primary key default gen_random_uuid(),
  subscription_id     uuid not null references public.subscriptions on delete restrict,
  user_id             uuid references public.profiles on delete set null,
  provider            public.payment_provider not null,
  provider_payment_id text,
  amount_clp          integer not null check (amount_clp >= 0),
  status              public.payment_status not null default 'pending',
  paid_at             timestamptz,
  registered_by       uuid references public.profiles on delete set null,
  created_at          timestamptz not null default now(),
  unique (provider, provider_payment_id),
  check (status <> 'approved' or paid_at is not null)
);
create index on public.payments (user_id, created_at desc);
create index on public.payments (subscription_id);

-- Idempotencia: un aviso repetido del proveedor no se procesa dos veces.
create table public.payment_events (
  provider     public.payment_provider not null,
  event_id     text not null,
  received_at  timestamptz not null default now(),
  processed_at timestamptz,
  error        text,
  primary key (provider, event_id)
);

create function private.audit_plan() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  perform private.log_action(lower(tg_op), 'subscription_plans', coalesce(new.id, old.id)::text,
    jsonb_build_object('code', coalesce(new.code, old.code), 'price_clp', new.price_clp, 'old_price_clp', old.price_clp));
  return null;
end $$;
create trigger plans_audit after insert or update or delete on public.subscription_plans
  for each row execute function private.audit_plan();
create trigger t_touch before update on public.subscription_plans for each row execute function private.touch_updated_at();
create trigger t_touch before update on public.subscriptions      for each row execute function private.touch_updated_at();

-- Suscripción que da acceso AHORA (vence sola aunque falle una tarea programada).
create function private.active_plan(uid uuid) returns public.subscription_plans
language sql stable security definer set search_path = '' as $$
  select p.* from public.subscriptions s join public.subscription_plans p on p.id = s.plan_id
  where s.user_id = uid and s.status = 'active' and s.current_period_end > now()
  limit 1
$$;

create function public.my_entitlements() returns jsonb
language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'tier', coalesce(p.tier, 'free'), 'plan_name', p.name,
    'custom_routine', coalesce(p.includes_custom_routine, false),
    'chat', coalesce(p.includes_chat, false),
    'sessions_per_period', coalesce(p.sessions_per_period, 0),
    'expires_at', (select s.current_period_end from public.subscriptions s
                   where s.user_id = (select auth.uid()) and s.status = 'active' and s.current_period_end > now()))
  from (select 1) one left join lateral private.active_plan((select auth.uid())) p on true
$$;
