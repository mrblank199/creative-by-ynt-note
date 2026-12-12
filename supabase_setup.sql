-- CREATIVE BY YNT Notes — dedicated Supabase project only.
-- This migration has already been applied to project afqovcbnfbcdybphvuqa.
-- Keep this file as the reproducible setup reference.

create table if not exists public.notes (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  payload jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.notes enable row level security;

drop policy if exists "Users can read own notes" on public.notes;
create policy "Users can read own notes"
on public.notes for select to authenticated
using ((select auth.uid()) = user_id);

drop policy if exists "Users can insert own notes" on public.notes;
create policy "Users can insert own notes"
on public.notes for insert to authenticated
with check ((select auth.uid()) = user_id);

drop policy if exists "Users can update own notes" on public.notes;
create policy "Users can update own notes"
on public.notes for update to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

drop policy if exists "Users can delete own notes" on public.notes;
create policy "Users can delete own notes"
on public.notes for delete to authenticated
using ((select auth.uid()) = user_id);

grant select, insert, update, delete on public.notes to authenticated;

insert into storage.buckets (id, name, public)
values ('note-attachments', 'note-attachments', false)
on conflict (id) do nothing;

drop policy if exists "Users upload own note attachments" on storage.objects;
create policy "Users upload own note attachments"
on storage.objects for insert to authenticated
with check (bucket_id = 'note-attachments' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "Users read own note attachments" on storage.objects;
create policy "Users read own note attachments"
on storage.objects for select to authenticated
using (bucket_id = 'note-attachments' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "Users update own note attachments" on storage.objects;
create policy "Users update own note attachments"
on storage.objects for update to authenticated
using (bucket_id = 'note-attachments' and (storage.foldername(name))[1] = (select auth.uid())::text)
with check (bucket_id = 'note-attachments' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "Users delete own note attachments" on storage.objects;
create policy "Users delete own note attachments"
on storage.objects for delete to authenticated
using (bucket_id = 'note-attachments' and (storage.foldername(name))[1] = (select auth.uid())::text);
