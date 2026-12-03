-- Run once in Supabase: SQL Editor > New query > paste > Run.
-- Creates a public "shots" folder for screenshots. Only the admin can add, change or delete files.

insert into storage.buckets (id, name, public) values ('shots', 'shots', true)
on conflict (id) do nothing;

create policy "anyone views shots" on storage.objects for select using (bucket_id = 'shots');
create policy "admin adds shots" on storage.objects for insert with check (bucket_id = 'shots' and is_admin());
create policy "admin changes shots" on storage.objects for update using (bucket_id = 'shots' and is_admin());
create policy "admin deletes shots" on storage.objects for delete using (bucket_id = 'shots' and is_admin());
