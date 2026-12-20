-- Pruebas de permisos y reglas de negocio. Cualquier fallo aborta con error.
-- Personas: coach (…01), premium vinculada (…02), gratis sin vínculo (…03), otra coach (…04).
\set coach   '00000000-0000-4000-a000-000000000001'
\set premium '00000000-0000-4000-a000-000000000002'
\set gratis  '00000000-0000-4000-a000-000000000003'
\set otra    '00000000-0000-4000-a000-000000000004'

create schema t; grant usage on schema t to authenticated, anon;
create table t.vars (k text primary key, v uuid); grant all on t.vars to authenticated;
create table t.log (id serial, name text); grant all on t.log to authenticated, anon; grant usage on t.log_id_seq to authenticated, anon;
create function t.eq(name text, got anyelement, want anyelement) returns void language plpgsql as $$
begin
  if got is distinct from want then raise exception 'FALLA: % → obtuvo %, esperaba %', name, got, want; end if;
  insert into t.log (name) values (name);
end $$;
-- Ejecuta SQL y exige que falle con un texto o SQLSTATE dado
create function t.fails(name text, q text, want text) returns void language plpgsql as $$
begin
  begin execute q;
  exception when others then
    if sqlerrm like '%' || want || '%' or sqlstate = want then insert into t.log (name) values (name); return; end if;
    raise exception 'FALLA: % → error inesperado: % (%)', name, sqlerrm, sqlstate;
  end;
  raise exception 'FALLA: % → se permitió y debía rechazarse', name;
end $$;
-- Ejecuta un UPDATE/DELETE y devuelve cuántas filas tocó (RLS filtra en silencio)
create function t.rows(q text) returns int language plpgsql as $$
declare n int; begin execute q; get diagnostics n = row_count; return n; end $$;
create function t.login(uid uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated')::text, false) $$;
create function t.v(k text) returns uuid language sql stable as $$ select v from t.vars where vars.k = $1 $$;

insert into auth.users (id, email, raw_user_meta_data) values (:'otra', 'otra@renacer.test', '{"full_name":"Otra coach","role":"admin","policy_version":"2026-12"}');
select t.eq('registro deja constancia de consentimientos', (select count(*) from public.user_consents where user_id = :'otra'), 2::bigint);
insert into public.user_roles values (:'otra', 'trainer');
insert into public.trainer_profiles (id, display_name) values (:'otra', 'Otra coach');

-- ───────── Anónimo
set role anon;
select t.fails('anónimo no lee perfiles', 'select * from public.profiles', '42501');
select t.fails('anónimo no lee ejercicios', 'select * from public.exercises', '42501');
select t.fails('anónimo no ejecuta RPC', 'select public.my_entitlements()', '42501');
reset role;

-- ───────── Usuario gratuito
select t.login(:'gratis'); set role authenticated;
select t.eq('ve solo su perfil', (select count(*) from public.profiles), 1::bigint);
select t.fails('no puede darse un rol', format('insert into public.user_roles values (%L, ''admin'')', :'gratis'), '42501');
select t.fails('no puede crearse una suscripción', format('insert into public.subscriptions (user_id, plan_id, provider, price_clp) select %L, id, ''manual'', 0 from public.subscription_plans limit 1', :'gratis'), '42501');
select t.eq('su nivel es gratuito', public.my_entitlements() ->> 'tier', 'free');
select t.eq('ve la biblioteca', (select count(*) >= 35 from public.exercises), true);
select t.eq('búsqueda sin tildes', (select count(*) from public.search_exercises('BICEPS')) > 0, true);
select t.eq('búsqueda trata % como texto', (select count(*) from public.search_exercises('%')), 0::bigint);
select t.eq('filtro por grupo y equipo', (select count(*) from public.search_exercises(p_muscle => 'pecho', p_equipment => 'sin-equipo')), 1::bigint);
select t.fails('no crea ejercicios', 'insert into public.exercises (slug,name,type,primary_muscle_group_id) values (''x'',''Xx'',''band'',1)', '42501');
select t.eq('no edita ejercicios', t.rows('update public.exercises set name = ''hack'''), 0);
select t.fails('no lee auditoría de pagos', 'select * from public.payment_events', '42501');
select t.eq('no ve auditoría', (select count(*) from public.audit_log), 0::bigint);
select t.fails('menor de edad rechazado', format('update public.profiles set birth_date = current_date - 6000 where id = %L', :'gratis'), 'age_restricted');
select t.fails('peso sin consentimiento rechazado', format('insert into public.body_measurements (user_id, weight_kg) values (%L, 80)', :'gratis'), '42501');
insert into public.user_consents (user_id, consent, policy_version) values (:'gratis', 'health_data', 'v1');
insert into public.body_measurements (user_id, measured_on, weight_kg) values (:'gratis', current_date - 30, 82), (:'gratis', current_date, 80);
select t.eq('peso inicial derivado', (select initial_weight_kg from public.weight_summary), 82::numeric);
select t.eq('peso actual derivado', (select current_weight_kg from public.weight_summary), 80::numeric);

-- Rutinas: copiar sugerida, editar con versiones
select t.eq('ve rutinas sugeridas', (select count(*) from public.routines where kind = 'suggested'), 4::bigint);
select t.eq('no edita sugeridas', t.rows('update public.routines set title = ''x'' where kind = ''suggested'''), 0);
insert into t.vars select 'copia', public.copy_routine((select id from public.routines where title = 'Push Pull Legs'));
select t.eq('copia es personal y publicada', (select kind = 'personal' and current_version_id is not null from public.routines where id = t.v('copia')), true);
select t.eq('copia trae 3 días', (select count(*) from public.routine_days d join public.routines r on r.current_version_id = d.routine_version_id where r.id = t.v('copia')), 3::bigint);
insert into t.vars select 'v1', current_version_id from public.routines where id = t.v('copia');
select t.eq('versión publicada no editable', t.rows(format('update public.routine_days set name = ''x'' where routine_version_id = %L', t.v('v1'))), 0);
insert into t.vars select 'v2', public.start_routine_draft(t.v('copia'));
select t.eq('un solo borrador', public.start_routine_draft(t.v('copia')), t.v('v2'));
update public.routine_days set name = 'Empuje pesado' where routine_version_id = t.v('v2') and position = 1;
select t.eq('publicar devuelve v2', public.publish_routine(t.v('copia'), 'Más carga'), t.v('v2'));
select t.eq('v1 conserva su contenido', (select name from public.routine_days where routine_version_id = t.v('v1') and position = 1), 'Empuje');
select t.fails('no transfiere su rutina', format('update public.routines set owner_id = %L where id = %L', :'premium', t.v('copia')), '42501');

-- Entrenamiento y récords
insert into public.workouts (id, user_id, routine_id, routine_version_id, title, started_at)
values ('10000000-0000-4000-a000-000000000001', :'gratis', t.v('copia'), t.v('v2'), 'Empuje', now() - interval '3 days');
select t.fails('no hay dos sesiones abiertas', format('insert into public.workouts (user_id, title) values (%L, ''Otra'')', :'gratis'), '23505');
select t.fails('no se completa sin el servidor', 'update public.workouts set status = ''completed''', '23514');
select t.fails('no se cierra vacío', 'select public.finish_workout(''10000000-0000-4000-a000-000000000001'')', 'workout_is_empty');
insert into public.workout_exercises (id, workout_id, exercise_id, position)
select '20000000-0000-4000-a000-000000000001', '10000000-0000-4000-a000-000000000001', id, 1 from public.exercises where slug = 'press-banca';
insert into public.workout_sets (workout_exercise_id, position, type, weight_kg, reps, completed_at) values
  ('20000000-0000-4000-a000-000000000001', 1, 'warmup', 10, 15, now()),
  ('20000000-0000-4000-a000-000000000001', 2, 'working', 20, 12, now()),
  ('20000000-0000-4000-a000-000000000001', 3, 'working', 25, 10, now()),
  ('20000000-0000-4000-a000-000000000001', 4, 'working', 30, 8, now()),
  ('20000000-0000-4000-a000-000000000001', 5, 'working', 99, 8, null);
create temp table r1 as select public.finish_workout('10000000-0000-4000-a000-000000000001', now() - interval '3 days' + interval '50 minutes') j;
select t.eq('volumen 20×12+25×10+30×8', (select (j ->> 'volume_kg')::numeric from r1), 730::numeric);
select t.eq('duración 50 min', (select (j ->> 'duration_seconds')::int from r1), 3000);
select t.eq('3 récords iniciales', (select jsonb_array_length(j -> 'records') from r1), 3);
select t.eq('finalizar es idempotente', public.finish_workout('10000000-0000-4000-a000-000000000001'), (select j from r1));
select t.fails('no reabre cerrados', 'update public.workouts set status = ''in_progress''', 'workout_already_closed');
select t.eq('rendimiento anterior', (select max(weight_kg) from public.last_performance((select id from public.exercises where slug = 'press-banca'))), 30::numeric);
insert into public.workouts (id, user_id, routine_id, title, started_at) values ('10000000-0000-4000-a000-000000000002', :'gratis', t.v('copia'), 'Empuje', now() - interval '1 hour');
insert into public.workout_exercises (id, workout_id, exercise_id, position)
select '20000000-0000-4000-a000-000000000002', '10000000-0000-4000-a000-000000000002', id, 1 from public.exercises where slug = 'press-banca';
insert into public.workout_sets (workout_exercise_id, position, weight_kg, reps, completed_at) values ('20000000-0000-4000-a000-000000000002', 1, 32.5, 5, now());
create temp table r2 as select public.finish_workout('10000000-0000-4000-a000-000000000002') j;
select t.eq('solo el peso máximo es récord', (select j -> 'records' -> 0 ->> 'type' || jsonb_array_length(j -> 'records') from r2), 'max_weight1');
select t.eq('compara con el anterior', (select (j ->> 'previous_volume_kg')::numeric from r2), 730::numeric);
select t.fails('no falsifica récords', 'insert into public.personal_records (user_id, exercise_id, workout_id, type, value, achieved_at) select user_id, exercise_id, workout_id, type, 999, now() from public.personal_records limit 1', '42501');
select t.fails('gratuito no reserva', format('select public.request_appointment(%L, now() + interval ''1 day'')', :'coach'), 'client_not_linked');
reset role;

-- ───────── Coach: solo clientes vinculados
select t.login(:'coach'); set role authenticated;
select t.eq('coach ve su perfil y el de su clienta', (select count(*) from public.profiles), 2::bigint);
select t.eq('coach no ve entrenamientos ajenos', (select count(*) from public.workouts), 0::bigint);
select t.eq('coach no ve pesos ajenos', (select count(*) from public.body_measurements), 0::bigint);
select t.eq('coach no ve rutinas personales ajenas', (select count(*) from public.routines where kind = 'personal'), 0::bigint);
select t.fails('coach no asigna a no vinculados', format('select public.copy_routine(id, %L) from public.routines where title = ''Push Pull Legs''', :'gratis'), 'client_not_linked');
insert into t.vars select 'asignada', public.copy_routine((select id from public.routines where title = 'Push Pull Legs'), :'premium', 'Plan de enero');
insert into public.trainer_clients (trainer_id, client_id) values (:'coach', :'gratis');
select t.fails('coach no acepta por el cliente', format('update public.trainer_clients set status = ''active'' where client_id = %L', :'gratis'), 'only_client_accepts_link');
select t.eq('vínculo pendiente no da acceso', (select count(*) from public.workouts), 0::bigint);
select t.eq('admin edita el catálogo', t.rows('update public.exercises set description = description || ''.'' where slug = ''plancha'''), 1);
select t.eq('y queda auditado', (select count(*) > 0 from public.audit_log where entity = 'exercises' and actor_id = :'coach'), true);
select t.fails('media sin licencia rechazada', 'update public.exercises set video_path = ''a.mp4'' where slug = ''plancha''', 'media_needs_license');
reset role;

-- ───────── Clienta Premium
select t.login(:'premium'); set role authenticated;
select t.eq('no ve borrador de la coach', (select count(*) from public.routine_versions where routine_id = t.v('asignada')), 0::bigint);
select t.fails('no publica rutina asignada', format('select public.publish_routine(%L)', t.v('asignada')), 'forbidden');
select t.eq('nivel Premium Plus', public.my_entitlements() ->> 'tier', 'premium_plus');
select t.eq('no ve al usuario gratuito', (select count(*) from public.profiles), 1::bigint);
select t.fails('foto sin consentimiento rechazada', format('insert into public.progress_photos (user_id, storage_path) values (%1$L, %1$L || ''/a.jpg'')', :'premium'), '42501');
insert into public.user_consents (user_id, consent, policy_version) values (:'premium', 'progress_photos', 'v1');
insert into public.progress_photos (user_id, storage_path) values (:'premium', :'premium' || '/a.jpg');
insert into storage.objects (bucket_id, name) values ('progress-photos', :'premium' || '/a.jpg');
select t.fails('no sube a carpeta ajena', format('insert into storage.objects (bucket_id, name) values (''progress-photos'', %L || ''/b.jpg'')', :'gratis'), '42501');
reset role;
select t.login(:'coach'); set role authenticated;
select t.eq('coach no ve foto privada', (select count(*) from public.progress_photos) + (select count(*) from storage.objects), 0::bigint);
select public.publish_routine(t.v('asignada'));
reset role;
select t.login(:'premium'); set role authenticated;
update public.progress_photos set shared_with_trainer = true;
select t.eq('aviso de rutina nueva', (select count(*) from public.notifications where type = 'routine_updated'), 1::bigint);
select t.eq('ahora ve la rutina asignada', (select count(*) from public.routines where id = t.v('asignada')), 1::bigint);
select t.eq('pero no la puede editar', t.rows(format('update public.routines set title = ''x'' where id = %L', t.v('asignada'))), 0);
reset role;
select t.login(:'coach'); set role authenticated;
select t.eq('coach ve foto autorizada', (select count(*) from public.progress_photos) + (select count(*) from storage.objects), 2::bigint);
reset role;

-- ───────── Agenda (próximo lunes 10:00, hora de Santiago)
create table t.slot as select ((date_trunc('week', now() at time zone 'America/Santiago') + interval '7 days 10 hours') at time zone 'America/Santiago') as s;
grant select on t.slot to authenticated;
select t.login(:'premium'); set role authenticated;
insert into t.vars select 'cita', public.request_appointment(:'coach', (select s from t.slot));
select t.fails('fuera de horario rechazado', format('select public.request_appointment(%L, (select s + interval ''8 hours'' from t.slot))', :'coach'), 'slot_not_available');
select t.fails('mismo horario rechazado', format('select public.request_appointment(%L, (select s + interval ''30 minutes'' from t.slot))', :'coach'), '23P01');
select t.fails('clienta no se autoconfirma', format('select public.set_appointment_status(%L, ''confirmed'')', t.v('cita')), 'invalid_transition');
select public.request_appointment(:'coach', (select s + interval '1 day' from t.slot));
select t.fails('respeta cupo del plan', format('select public.request_appointment(%L, (select s + interval ''2 days'' from t.slot))', :'coach'), 'session_quota_reached');
reset role;
select t.login(:'coach'); set role authenticated;
select public.set_appointment_status(t.v('cita'), 'confirmed');
select t.fails('no marca realizada antes de tiempo', format('select public.set_appointment_status(%L, ''completed'')', t.v('cita')), 'invalid_transition');
insert into public.conversations (trainer_id, client_id) values (:'coach', :'premium');
insert into public.messages (conversation_id, sender_id, kind, body) select id, :'coach', 'observation', 'Buen trabajo' from public.conversations;
select t.fails('no suplanta remitente', format('insert into public.messages (conversation_id, sender_id, body) select id, %L, ''x'' from public.conversations', :'premium'), '42501');
reset role;

-- ───────── Guías de la coach
select t.login(:'coach'); set role authenticated;
insert into public.coach_guides (id, trainer_id, title, body, category, audience) values
  ('30000000-0000-4000-a000-000000000001', :'coach', 'Desayunos altos en proteína', 'Ideas para empezar el día.', 'nutrition', 'paid'),
  ('30000000-0000-4000-a000-000000000002', :'coach', 'Hidratación', 'Agua durante el día.', 'habits', 'linked'),
  ('30000000-0000-4000-a000-000000000003', :'coach', 'Plan de Ana', 'Solo para ella.', 'nutrition', 'selected');
select t.fails('no publica una guía vacía', 'insert into public.coach_guides (trainer_id, title, published_at) select id, ''Vacía'', now() from public.trainer_profiles where id = auth.uid()', '23514');
select t.fails('portada fuera de su carpeta', format('update public.coach_guides set cover_path = %L where id = ''30000000-0000-4000-a000-000000000001''', :'otra' || '/x.jpg'), '23514');
reset role;
select t.login(:'premium'); set role authenticated;
select t.eq('borrador de guía invisible', (select count(*) from public.coach_guides), 0::bigint);
reset role;
select t.login(:'coach'); set role authenticated;
update public.coach_guides set published_at = now(), cover_path = :'coach' || '/desayunos.jpg' where id in ('30000000-0000-4000-a000-000000000001', '30000000-0000-4000-a000-000000000002');
update public.coach_guides set published_at = now() where id = '30000000-0000-4000-a000-000000000003';
insert into storage.objects (bucket_id, name) values ('coach-guides', :'coach' || '/desayunos.jpg');
select t.fails('no sube a carpeta de otra coach', format('insert into storage.objects (bucket_id, name) values (''coach-guides'', %L)', :'otra' || '/x.jpg'), '42501');
reset role;
select t.login(:'premium'); set role authenticated;
select t.eq('clienta Premium ve guías de pago y generales', (select string_agg(title, ',' order by title) from public.coach_guides), 'Desayunos altos en proteína,Hidratación');
select t.eq('avisos de guías', (select count(*) from public.notifications where type = 'new_guide'), 2::bigint);
select t.eq('ve la portada autorizada', (select count(*) from storage.objects where bucket_id = 'coach-guides'), 1::bigint);
select t.eq('plan informa guías', (public.my_entitlements() ->> 'guides')::boolean, true);
select t.fails('clienta no crea guías', format('insert into public.coach_guides (trainer_id, title) values (%L, ''x'')', :'coach'), '42501');
select t.eq('clienta no edita guías', t.rows('update public.coach_guides set title = ''hack'''), 0);
reset role;
select t.login(:'coach'); set role authenticated;
select t.fails('no elige destinatarios no vinculados', format('insert into public.coach_guide_recipients values (''30000000-0000-4000-a000-000000000003'', %L)', :'gratis'), '42501');
insert into public.coach_guide_recipients (guide_id, client_id) values ('30000000-0000-4000-a000-000000000003', :'premium');
reset role;
select t.login(:'premium'); set role authenticated;
select t.eq('ve la guía elegida y su aviso', (select count(*) from public.coach_guides) * 10 + (select count(*) from public.notifications where type = 'new_guide'), 33::bigint);
reset role;
select t.login(:'gratis'); set role authenticated;
select t.eq('sin vínculo no ve guías ni archivos', (select count(*) from public.coach_guides) + (select count(*) from storage.objects where bucket_id = 'coach-guides'), 0::bigint);
reset role;
select t.login(:'coach'); set role authenticated;
update public.coach_guides set archived_at = now() where id = '30000000-0000-4000-a000-000000000003';
reset role;
select t.login(:'premium'); set role authenticated;
select t.eq('guía archivada deja de verse', (select count(*) from public.coach_guides), 2::bigint);
reset role;

-- ───────── Otra coach: aislamiento total
select t.login(:'otra'); set role authenticated;
select t.eq('metadata del registro no otorga admin', (select count(*) from public.user_roles where role = 'admin'), 0::bigint);
select t.eq('otra coach no ve nada ajeno', (select count(*) from public.profiles) + (select count(*) from public.trainer_clients)
  + (select count(*) from public.appointments) + (select count(*) from public.messages) + (select count(*) from public.subscriptions)
  + (select count(*) from public.progress_photos) + (select count(*) from public.routines where kind <> 'suggested')
  + (select count(*) from public.coach_guides), 1::bigint);
reset role;

-- ───────── Suscripción vencida
update public.subscriptions set current_period_start = now() - interval '2 months', current_period_end = now() - interval '1 minute';
select t.login(:'premium'); set role authenticated;
select t.eq('al vencer vuelve a gratuito', public.my_entitlements() ->> 'tier', 'free');
select t.eq('conserva el historial de chat', (select count(*) from public.messages), 1::bigint);
select t.eq('pierde guías de pago, conserva las generales', (select string_agg(title, ',') from public.coach_guides), 'Hidratación');
select t.fails('pero no puede escribir', format('insert into public.messages (conversation_id, sender_id, body) select id, %L, ''hola'' from public.conversations', :'premium'), '42501');
reset role;

-- ───────── Revocar vínculo y eliminar cuentas
update public.trainer_clients set status = 'ended' where client_id = :'premium';
select t.login(:'coach'); set role authenticated;
select t.eq('al terminar el vínculo pierde acceso', (select count(*) from public.profiles) + (select count(*) from public.progress_photos), 1::bigint);
reset role; select set_config('request.jwt.claims', '', false);
select t.fails('versión publicada inmutable para todos', format('delete from public.routine_versions where id = %L', t.v('v1')), 'published_version_is_immutable');
delete from auth.users where id = :'gratis';
select t.eq('eliminar cuenta borra entrenamientos', (select count(*) from public.workouts), 0::bigint);
delete from auth.users where id = :'coach';
select t.eq('eliminar coach conserva rutina del cliente', (select count(*) from public.routines where id = t.v('asignada')), 1::bigint);

-- ───────── Esquema
select t.eq('RLS activo en todas las tablas', (select count(*) from pg_class c join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity), 0::bigint);
select t.eq('toda función SECURITY DEFINER fija search_path', (select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
  where n.nspname in ('public','private') and p.prosecdef and not coalesce(array_to_string(p.proconfig, ',') like '%search_path=%', false)), 0::bigint);
select t.eq('FK sin índice', (select string_agg(conrelid::regclass || '(' || conname || ')', ', ') from pg_constraint c
  join pg_namespace n on n.oid = c.connamespace where n.nspname = 'public' and contype = 'f' and confdeltype in ('c','r')
  and not exists (select 1 from pg_index i where i.indrelid = c.conrelid and (i.indkey::int2[])[0] = c.conkey[1])), null::text);
select '  ' || count(*) || ' comprobaciones correctas' as resultado from t.log;
