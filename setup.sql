-- AUTHOR ACADEMY v1 — SHARED SUPABASE SETUP
-- Run once in the Supabase SQL Editor.

alter table public.apps add column if not exists subject text;
alter table public.student_results add column if not exists activity_name text;

insert into public.apps (app_key, app_name, subject, active)
values ('author-academy', 'Author Academy', 'English', true)
on conflict (app_key) do update set
  app_name = excluded.app_name,
  subject = excluded.subject,
  active = true;

grant select on public.students to anon;
grant select on public.apps to anon;
grant insert, select on public.student_results to anon;

alter table public.students enable row level security;
alter table public.apps enable row level security;
alter table public.student_results enable row level security;

drop policy if exists "author academy read active students" on public.students;
create policy "author academy read active students"
on public.students for select to anon
using (active = true);

drop policy if exists "author academy read app" on public.apps;
create policy "author academy read app"
on public.apps for select to anon
using (app_key = 'author-academy' and active = true);

drop policy if exists "author academy insert results" on public.student_results;
create policy "author academy insert results"
on public.student_results for insert to anon
with check (
  app_id = (select id from public.apps where app_key = 'author-academy' limit 1)
);

drop policy if exists "author academy read results" on public.student_results;
create policy "author academy read results"
on public.student_results for select to anon
using (
  app_id = (select id from public.apps where app_key = 'author-academy' limit 1)
);
