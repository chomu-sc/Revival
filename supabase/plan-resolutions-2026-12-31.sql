-- 나에게 쓰는 한 줄 (2026-12-31)
-- 해마다 한 줄 다짐을 적어 두고, 진행률 50%를 넘긴 뒤와 12월에 앱에서 다시 보여줘요.
-- 새 테이블만 더해요. 기존 테이블·데이터는 건드리지 않아요. 본인만 보기·쓰기·고치기·지우기.
create table if not exists public.plan_resolutions (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  year smallint not null check (year between 2000 and 2100),
  note text not null check (char_length(trim(note)) between 1 and 60),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, year)
);
alter table public.plan_resolutions enable row level security;
drop policy if exists "plan resolutions: own read" on public.plan_resolutions;
create policy "plan resolutions: own read" on public.plan_resolutions for select to authenticated using (user_id = auth.uid());
drop policy if exists "plan resolutions: own insert" on public.plan_resolutions;
create policy "plan resolutions: own insert" on public.plan_resolutions for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "plan resolutions: own update" on public.plan_resolutions;
create policy "plan resolutions: own update" on public.plan_resolutions for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "plan resolutions: own delete" on public.plan_resolutions;
create policy "plan resolutions: own delete" on public.plan_resolutions for delete to authenticated using (user_id = auth.uid());
revoke all on public.plan_resolutions from anon;
grant select, insert, update, delete on public.plan_resolutions to authenticated;
