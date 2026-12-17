create or replace function public.lookup_email_by_username(p_username text)
returns text language sql stable security definer as $$
  select u.email
  from auth.users u
  join public.profiles p on p.id = u.id
  where lower(p.username) = lower(trim(p_username)) and p.active = true
  limit 1;
$$;
grant execute on function public.lookup_email_by_username(text) to anon, authenticated;

create policy "jami_uploads_public_read" on storage.objects for select using (bucket_id = 'jami-uploads');
create policy "jami_uploads_auth_insert" on storage.objects for insert to authenticated with check (bucket_id = 'jami-uploads');
create policy "jami_uploads_auth_update" on storage.objects for update to authenticated using (bucket_id = 'jami-uploads');

-- Aktifkan Realtime agar semua user otomatis refresh saat ada perubahan
alter publication supabase_realtime add table public.jadwal, public.tokoh, public.chat_messages, public.profiles, public.tindak_lanjut, public.app_settings;
