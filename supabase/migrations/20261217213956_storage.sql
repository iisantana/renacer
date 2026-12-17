-- =============================================================================
-- 09 · Storage. Todos los buckets son privados: se accede con URL firmada.
--     Ruta obligatoria en archivos personales: {user_id}/archivo
-- =============================================================================
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values
  ('avatars',         'avatars',         false,   2097152, array['image/jpeg','image/png','image/webp']),
  ('exercise-media',  'exercise-media',  false,  52428800, array['image/jpeg','image/png','image/webp','video/mp4']),
  ('coach-videos',    'coach-videos',    false, 104857600, array['video/mp4']),
  ('progress-photos', 'progress-photos', false,  10485760, array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

create function private.can_view_photo(path text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.progress_photos
                 where storage_path = path and shared_with_trainer and private.is_trainer_of(user_id))
$$;
-- El video de una coach lo ven sus clientes vinculados. La carpeta es el id de la coach.
create function private.can_view_coach_video(path text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.trainer_clients
                 where trainer_id::text = split_part(path, '/', 1)
                   and client_id = (select auth.uid()) and status = 'active')
$$;
create function private.can_view_avatar(path text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.trainer_profiles where id::text = split_part(path, '/', 1) and is_active)
      or exists (select 1 from public.trainer_clients where client_id::text = split_part(path, '/', 1)
                   and trainer_id = (select auth.uid()) and status = 'active')
$$;
revoke all on function private.can_view_photo, private.can_view_coach_video, private.can_view_avatar from public;
grant execute on function private.can_view_photo, private.can_view_coach_video, private.can_view_avatar
  to authenticated, service_role;

create policy renacer_carpeta_propia on storage.objects for all to authenticated
  using (bucket_id in ('avatars','progress-photos') and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id in ('avatars','progress-photos') and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy renacer_fotos_compartidas on storage.objects for select to authenticated
  using (bucket_id = 'progress-photos' and private.can_view_photo(name));
create policy renacer_avatares on storage.objects for select to authenticated
  using (bucket_id = 'avatars' and private.can_view_avatar(name));
create policy renacer_media_leer on storage.objects for select to authenticated using (bucket_id = 'exercise-media');
create policy renacer_media_admin on storage.objects for all to authenticated
  using (bucket_id = 'exercise-media' and private.has_role('admin'))
  with check (bucket_id = 'exercise-media' and private.has_role('admin'));
create policy renacer_videos_coach on storage.objects for all to authenticated
  using (bucket_id = 'coach-videos' and (storage.foldername(name))[1] = (select auth.uid())::text and private.has_role('trainer'))
  with check (bucket_id = 'coach-videos' and (storage.foldername(name))[1] = (select auth.uid())::text and private.has_role('trainer'));
create policy renacer_videos_cliente on storage.objects for select to authenticated
  using (bucket_id = 'coach-videos' and private.can_view_coach_video(name));
