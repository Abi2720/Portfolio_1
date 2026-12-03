-- Run this once in Supabase: SQL Editor > New query > paste > Run.

create table if not exists site (id int primary key default 1, content jsonb not null);
create table if not exists events (
  id bigserial primary key, kind text not null, label text,
  visitor text, ref text, created_at timestamptz default now());
create table if not exists messages (
  id bigserial primary key, name text, email text, body text not null,
  read boolean default false, created_at timestamptz default now());

create or replace function is_admin() returns boolean language sql stable as
$$ select (auth.jwt() ->> 'email') = 'indiramurugann@gmail.com' $$;

alter table site enable row level security;
alter table events enable row level security;
alter table messages enable row level security;

create policy "anyone reads site" on site for select using (true);
create policy "admin writes site" on site for all using (is_admin()) with check (is_admin());

create policy "anyone logs events" on events for insert
  with check (kind in ('visit','click','open') and length(coalesce(label,'')) < 120);
create policy "admin reads events" on events for select using (is_admin());

create policy "anyone sends message" on messages for insert
  with check (length(body) between 1 and 2000);
create policy "admin manages messages" on messages for all using (is_admin()) with check (is_admin());
