-- =============================================================================
-- 01 · Base: extensiones, esquema privado, tipos y utilidades
-- =============================================================================
set client_min_messages = warning;
create schema if not exists extensions;
create extension if not exists btree_gist with schema extensions;
create extension if not exists pg_trgm    with schema extensions;
create extension if not exists unaccent   with schema extensions;

-- Funciones auxiliares de seguridad. Este esquema NO se expone por la API.
create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to authenticated, service_role;

create type public.fitness_goal as enum
  ('fat_loss','muscle_gain','hypertrophy','strength','endurance','toning','maintenance','general_conditioning');
create type public.experience_level as enum ('beginner','intermediate','advanced');
create type public.exercise_type as enum
  ('dumbbell','barbell','machine','cable','bodyweight','band','functional','cardio');
create type public.routine_kind as enum ('personal','assigned','template','suggested');
create type public.version_status as enum ('draft','published');
create type public.workout_status as enum ('in_progress','paused','completed','discarded');
create type public.set_type as enum ('warmup','working','drop','failure');
create type public.record_type as enum ('max_weight','estimated_1rm','max_reps','max_session_volume');
create type public.link_status as enum ('pending','active','paused','ended');
create type public.plan_tier as enum ('free','premium','premium_plus');
create type public.subscription_status as enum
  ('pending','active','past_due','suspended','cancelled','expired');
create type public.payment_provider as enum ('google_play','mercado_pago','manual');
create type public.payment_status as enum ('pending','approved','rejected','refunded');
create type public.appointment_status as enum
  ('requested','confirmed','rejected','cancelled','completed','no_show');
create type public.message_kind as enum ('text','observation','instruction');
create type public.notification_type as enum
  ('workout_pending','routine_updated','appointment_update','new_feedback',
   'new_message','subscription_expiring','progress_reminder');
create type public.consent_type as enum ('terms','personal_data','health_data','progress_photos');

create function private.touch_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  return new;
end $$;

-- unaccent() no es IMMUTABLE; con el diccionario fijo sí es seguro indexarla.
create function private.normalize_text(input text) returns text
language sql immutable parallel safe strict set search_path = '' as $$
  select lower(extensions.unaccent('extensions.unaccent'::regdictionary, input))
$$;
