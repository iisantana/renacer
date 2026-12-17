-- =============================================================================
-- 08 · Row Level Security y privilegios
--     Se parte de cero: sin GRANT explícito y sin política, no hay acceso.
-- =============================================================================
revoke all on all tables    in schema public from anon, authenticated;
revoke all on all functions in schema public from public, anon, authenticated;
revoke all on all functions in schema private from public, anon, authenticated;
alter default privileges in schema public  revoke all on tables from anon, authenticated;
alter default privileges in schema public  revoke execute on functions from public, anon, authenticated;
alter default privileges in schema private revoke execute on functions from public;

do $$ declare t record; begin
  for t in select tablename from pg_tables where schemaname = 'public' loop
    execute format('alter table public.%I enable row level security', t.tablename);
  end loop;
end $$;
grant all on all tables in schema public to service_role;
grant execute on all functions in schema public, private to service_role;

-- Funciones que necesitan las políticas y la API
grant execute on function
  private.has_role(text), private.is_trainer_of(uuid), private.are_linked(uuid, uuid), private.can_view_user(uuid),
  private.can_view_routine(uuid), private.can_edit_routine(uuid), private.can_view_version(uuid),
  private.can_edit_version(uuid), private.day_version(uuid), private.owns_workout(uuid),
  private.can_view_workout(uuid), private.workout_of(uuid), private.in_conversation(uuid),
  private.can_write_message(uuid), private.normalize_text(text),
  private.has_consent(uuid, public.consent_type)
to authenticated;
grant execute on function
  public.search_exercises, public.start_routine_draft, public.publish_routine, public.copy_routine,
  public.last_performance, public.workout_summary, public.finish_workout, public.my_entitlements,
  public.request_appointment, public.set_appointment_status, public.reschedule_appointment
to authenticated;

-- ---------- Identidad ----------
grant select on public.roles, public.user_roles to authenticated;
create policy leer on public.roles for select to authenticated using (true);
create policy propios on public.user_roles for select to authenticated using (user_id = (select auth.uid()));

grant select on public.profiles to authenticated;
grant update (full_name, avatar_path, birth_date, sex, height_cm, goal, experience_level,
              available_weekdays, training_preferences, onboarding_completed_at) on public.profiles to authenticated;
create policy leer on public.profiles for select to authenticated using (private.can_view_user(id));
create policy editar on public.profiles for update to authenticated
  using (private.can_view_user(id)) with check (private.can_view_user(id));

grant select, update on public.user_preferences to authenticated;
create policy propias on public.user_preferences for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

grant select, insert (user_id, consent, policy_version), update (revoked_at) on public.user_consents to authenticated;
create policy leer on public.user_consents for select to authenticated using (user_id = (select auth.uid()));
create policy otorgar on public.user_consents for insert to authenticated with check (user_id = (select auth.uid()));
create policy retirar on public.user_consents for update to authenticated
  using (user_id = (select auth.uid()) and revoked_at is null) with check (user_id = (select auth.uid()));

grant select on public.trainer_profiles to authenticated;
grant update (display_name, bio, specialties, avatar_path, timezone, session_minutes) on public.trainer_profiles to authenticated;
create policy leer on public.trainer_profiles for select to authenticated using (is_active or id = (select auth.uid()));
create policy editar on public.trainer_profiles for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

grant select, insert (trainer_id, client_id, client_label), update (status, client_label) on public.trainer_clients to authenticated;
create policy partes on public.trainer_clients for select to authenticated
  using ((select auth.uid()) in (trainer_id, client_id));
create policy invitar on public.trainer_clients for insert to authenticated
  with check (trainer_id = (select auth.uid()) and private.has_role('trainer'));
create policy partes_editan on public.trainer_clients for update to authenticated
  using ((select auth.uid()) in (trainer_id, client_id)) with check ((select auth.uid()) in (trainer_id, client_id));

grant select on public.audit_log to authenticated;
create policy solo_admin on public.audit_log for select to authenticated using (private.has_role('admin'));

-- ---------- Catálogo ----------
grant select, insert, update, delete on public.muscle_groups, public.equipment, public.exercises,
  public.exercise_secondary_muscles, public.exercise_equipment to authenticated;
create policy leer on public.muscle_groups for select to authenticated using (true);
create policy leer on public.equipment     for select to authenticated using (true);
create policy leer on public.exercise_secondary_muscles for select to authenticated using (true);
create policy leer on public.exercise_equipment         for select to authenticated using (true);
-- Los archivados se siguen leyendo para que el historial muestre su nombre.
create policy leer on public.exercises for select to authenticated using (is_published or private.has_role('admin'));
create policy administrar on public.muscle_groups for all to authenticated using (private.has_role('admin')) with check (private.has_role('admin'));
create policy administrar on public.equipment     for all to authenticated using (private.has_role('admin')) with check (private.has_role('admin'));
create policy administrar on public.exercises     for all to authenticated using (private.has_role('admin')) with check (private.has_role('admin'));
create policy administrar on public.exercise_secondary_muscles for all to authenticated using (private.has_role('admin')) with check (private.has_role('admin'));
create policy administrar on public.exercise_equipment         for all to authenticated using (private.has_role('admin')) with check (private.has_role('admin'));

grant select, insert, delete on public.exercise_favorites, public.user_equipment to authenticated;
create policy propios on public.exercise_favorites for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy propios on public.user_equipment for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy coach_lee on public.user_equipment for select to authenticated using (private.is_trainer_of(user_id));

-- ---------- Rutinas ----------
grant select, delete on public.routines to authenticated;
grant insert (id, kind, owner_id, trainer_id, title, description, goal, level, estimated_minutes, starts_on, ends_on),
      update (title, description, goal, level, estimated_minutes, starts_on, ends_on, archived_at)
  on public.routines to authenticated;
create policy leer on public.routines for select to authenticated
  using (owner_id = (select auth.uid()) or trainer_id = (select auth.uid()) and private.can_edit_routine(id)
         or private.can_view_routine(id));
create policy crear on public.routines for insert to authenticated with check (case kind
  when 'personal'  then owner_id = (select auth.uid()) and trainer_id is null
  when 'template'  then owner_id = (select auth.uid()) and trainer_id = owner_id and private.has_role('trainer')
  when 'assigned'  then trainer_id = (select auth.uid()) and private.is_trainer_of(owner_id)
  when 'suggested' then private.has_role('admin') end);
create policy editar on public.routines for update to authenticated
  using (private.can_edit_routine(id)) with check (private.can_edit_routine(id));
create policy borrar on public.routines for delete to authenticated using (private.can_edit_routine(id));

-- Las versiones se crean y publican solo mediante start_routine_draft / publish_routine.
grant select, delete on public.routine_versions to authenticated;
create policy leer on public.routine_versions for select to authenticated using (private.can_view_version(id));
create policy descartar_borrador on public.routine_versions for delete to authenticated using (private.can_edit_version(id));

grant select, insert, update, delete on public.routine_days, public.routine_exercises to authenticated;
create policy leer on public.routine_days for select to authenticated using (private.can_view_version(routine_version_id));
create policy editar on public.routine_days for all to authenticated
  using (private.can_edit_version(routine_version_id)) with check (private.can_edit_version(routine_version_id));
create policy leer on public.routine_exercises for select to authenticated
  using (private.can_view_version(private.day_version(routine_day_id)));
create policy editar on public.routine_exercises for all to authenticated
  using (private.can_edit_version(private.day_version(routine_day_id)))
  with check (private.can_edit_version(private.day_version(routine_day_id)));

-- ---------- Entrenamiento ----------
grant select, delete on public.workouts to authenticated;
grant insert (id, user_id, routine_id, routine_version_id, routine_day_id, title, started_at, notes),
      update (title, status, paused_at, paused_seconds, notes) on public.workouts to authenticated;
create policy leer on public.workouts for select to authenticated using (private.can_view_user(user_id));
create policy crear on public.workouts for insert to authenticated with check (
  user_id = (select auth.uid())
  and (routine_id is null or private.can_view_routine(routine_id))
  and (routine_version_id is null or private.can_view_version(routine_version_id)));
create policy editar on public.workouts for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy borrar on public.workouts for delete to authenticated using (user_id = (select auth.uid()));

grant select, insert, update, delete on public.workout_exercises, public.workout_sets to authenticated;
create policy leer on public.workout_exercises for select to authenticated using (private.can_view_workout(workout_id));
create policy propios on public.workout_exercises for all to authenticated
  using (private.owns_workout(workout_id)) with check (private.owns_workout(workout_id));
create policy leer on public.workout_sets for select to authenticated
  using (private.can_view_workout(private.workout_of(workout_exercise_id)));
create policy propios on public.workout_sets for all to authenticated
  using (private.owns_workout(private.workout_of(workout_exercise_id)))
  with check (private.owns_workout(private.workout_of(workout_exercise_id)));

grant select on public.personal_records, public.weight_summary to authenticated;
create policy leer on public.personal_records for select to authenticated using (private.can_view_user(user_id));

grant select, insert, delete on public.workout_feedback to authenticated;
create policy leer on public.workout_feedback for select to authenticated using (private.can_view_workout(workout_id));
create policy comentar on public.workout_feedback for insert to authenticated
  with check (author_id = (select auth.uid()) and private.can_view_workout(workout_id));
create policy borrar on public.workout_feedback for delete to authenticated using (author_id = (select auth.uid()));

grant select, insert, update, delete on public.client_evaluations to authenticated;
create policy cliente_lee on public.client_evaluations for select to authenticated using (client_id = (select auth.uid()));
create policy coach on public.client_evaluations for all to authenticated
  using (trainer_id = (select auth.uid()) and private.is_trainer_of(client_id))
  with check (trainer_id = (select auth.uid()) and private.is_trainer_of(client_id));

grant select, insert, update, delete on public.body_measurements to authenticated;
create policy ver_y_editar on public.body_measurements for all to authenticated
  using (private.can_view_user(user_id))
  with check (private.can_view_user(user_id) and private.has_consent(user_id, 'health_data'));

grant select, insert, delete, update (pose, taken_on, shared_with_trainer) on public.progress_photos to authenticated;
create policy propias on public.progress_photos for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()) and private.has_consent(user_id, 'progress_photos'));
create policy coach_autorizada on public.progress_photos for select to authenticated
  using (shared_with_trainer and private.is_trainer_of(user_id));

-- ---------- Planes y pagos (solo lectura desde el teléfono) ----------
grant select, insert, update on public.subscription_plans to authenticated;
create policy leer on public.subscription_plans for select to authenticated using (is_active or private.has_role('admin'));
create policy administrar on public.subscription_plans for all to authenticated
  using (private.has_role('admin')) with check (private.has_role('admin'));
grant select on public.subscriptions, public.payments to authenticated;
create policy leer on public.subscriptions for select to authenticated
  using (user_id = (select auth.uid()) or (trainer_id = (select auth.uid()) and private.is_trainer_of(user_id)) or private.has_role('admin'));
create policy leer on public.payments for select to authenticated
  using (user_id = (select auth.uid()) or private.has_role('admin'));
-- payment_events: sin privilegios ni políticas, solo service_role.

-- ---------- Agenda ----------
grant select, insert, update, delete on public.trainer_availability, public.trainer_time_off to authenticated;
create policy leer on public.trainer_availability for select to authenticated
  using (private.are_linked(trainer_id, (select auth.uid())));
create policy propia on public.trainer_availability for all to authenticated
  using (trainer_id = (select auth.uid())) with check (trainer_id = (select auth.uid()));
create policy leer on public.trainer_time_off for select to authenticated
  using (private.are_linked(trainer_id, (select auth.uid())));
create policy propia on public.trainer_time_off for all to authenticated
  using (trainer_id = (select auth.uid())) with check (trainer_id = (select auth.uid()));
grant select on public.appointments to authenticated; -- se escribe solo por RPC
create policy partes on public.appointments for select to authenticated
  using ((select auth.uid()) in (trainer_id, client_id));
grant update (trainer_note, meeting_url) on public.appointments to authenticated;
create policy coach_anota on public.appointments for update to authenticated
  using (trainer_id = (select auth.uid())) with check (trainer_id = (select auth.uid()));

-- ---------- Chat y avisos ----------
grant select, insert (trainer_id, client_id) on public.conversations to authenticated;
create policy partes on public.conversations for select to authenticated
  using ((select auth.uid()) in (trainer_id, client_id));
create policy abrir on public.conversations for insert to authenticated
  with check ((select auth.uid()) in (trainer_id, client_id) and private.are_linked(trainer_id, client_id));
grant select, insert (id, conversation_id, sender_id, kind, body), update (read_at) on public.messages to authenticated;
create policy leer on public.messages for select to authenticated using (private.in_conversation(conversation_id));
create policy enviar on public.messages for insert to authenticated
  with check (sender_id = (select auth.uid()) and private.can_write_message(conversation_id));
create policy marcar_leido on public.messages for update to authenticated
  using (private.in_conversation(conversation_id) and sender_id is distinct from (select auth.uid()))
  with check (private.in_conversation(conversation_id));

grant select, update (read_at), delete on public.notifications to authenticated;
create policy propias on public.notifications for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
grant select, insert, update, delete on public.push_tokens to authenticated;
create policy propios on public.push_tokens for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
