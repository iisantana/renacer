-- =============================================================================
-- Datos de prueba: SOLO desarrollo local (`supabase db reset`). No ejecutar en producción.
-- Cuentas: coach@, premium@ y gratis@renacer.test · contraseña: renacer-local-2026
-- Los precios son ejemplos, no una propuesta comercial.
-- =============================================================================
insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change, email_change_token_new)
select '00000000-0000-0000-0000-000000000000', v.id::uuid, 'authenticated', 'authenticated', v.email,
  extensions.crypt('renacer-local-2026', extensions.gen_salt('bf')), now(),
  '{"provider":"email","providers":["email"]}', jsonb_build_object('full_name', v.name), now(), now(), '', '', '', ''
from (values
  ('00000000-0000-4000-a000-000000000001', 'coach@renacer.test',   'Coach de prueba'),
  ('00000000-0000-4000-a000-000000000002', 'premium@renacer.test', 'Clienta de prueba'),
  ('00000000-0000-4000-a000-000000000003', 'gratis@renacer.test',  'Usuario de prueba')) v(id, email, name);

insert into auth.identities (id, user_id, provider_id, provider, identity_data, last_sign_in_at, created_at, updated_at)
select gen_random_uuid(), id, id::text, 'email', jsonb_build_object('sub', id::text, 'email', email), now(), now(), now()
from auth.users where email like '%@renacer.test';

insert into public.user_roles (user_id, role) values
  ('00000000-0000-4000-a000-000000000001', 'trainer'), ('00000000-0000-4000-a000-000000000001', 'admin');
insert into public.trainer_profiles (id, display_name) values ('00000000-0000-4000-a000-000000000001', 'Coach de prueba');
insert into public.trainer_availability (trainer_id, weekday, start_time, end_time)
select '00000000-0000-4000-a000-000000000001', d, '09:00', '13:00' from generate_series(1, 5) d;

insert into public.subscription_plans (code, tier, name, description, price_clp, period_months, provider,
  includes_custom_routine, includes_chat, sessions_per_period, is_active, position) values
  ('gratis',       'free',         'Gratuito',     'Herramientas generales de entrenamiento',             0,     null, null,     false, false, 0, true, 1),
  ('premium',      'premium',      'Premium',      'Rutina personalizada y seguimiento',                  19990, 1,    'manual', true,  true,  0, true, 2),
  ('premium_plus', 'premium_plus', 'Premium Plus', 'Rutina personalizada, seguimiento y sesiones 1 a 1', 34990, 1,    'manual', true,  true,  2, true, 3);

insert into public.trainer_clients (trainer_id, client_id, status)
values ('00000000-0000-4000-a000-000000000001', '00000000-0000-4000-a000-000000000002', 'active');
insert into public.subscriptions (user_id, trainer_id, plan_id, status, provider, price_clp, current_period_start, current_period_end)
select '00000000-0000-4000-a000-000000000002', '00000000-0000-4000-a000-000000000001', id, 'active', 'manual', price_clp, now(), now() + interval '1 month'
from public.subscription_plans where code = 'premium_plus';

update public.subscription_plans set includes_guides = true where code in ('premium', 'premium_plus');
