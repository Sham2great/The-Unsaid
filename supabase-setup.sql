-- THE UNSAID: shared public journal
-- Run this in your Supabase project's SQL Editor.
create table if not exists public.entries (
  id bigint generated always as identity primary key,
  thought text not null check (char_length(btrim(thought)) between 3 and 500),
  signature text check (signature is null or char_length(signature) <= 32),
  created_at timestamptz not null default now()
);

alter table public.entries enable row level security;

drop policy if exists "Anyone can read public entries" on public.entries;
create policy "Anyone can read public entries"
on public.entries for select
to anon, authenticated
using (true);

drop policy if exists "Anyone can submit an entry" on public.entries;
create policy "Anyone can submit an entry"
on public.entries for insert
to anon, authenticated
with check (
  char_length(btrim(thought)) between 3 and 500
  and (signature is null or char_length(signature) <= 32)
);

grant select, insert on public.entries to anon, authenticated;
grant usage, select on sequence public.entries_id_seq to anon, authenticated;
