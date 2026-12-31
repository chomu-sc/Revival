-- 나에게 쓰는 한 줄 (2026-12-31)
-- 해마다 한 줄 다짐을 적어 두고, 목표의 절반을 읽었을 때와 12월에만 앱에서 다시 보여줘요.
-- 한 번 적으면 고치거나 지울 수 없어요 (update·delete 권한 없음). 계정을 지우면 함께 지워져요.
-- 새 테이블만 더해요. 기존 테이블·데이터는 건드리지 않아요. 본인만 보기·적기.
create table if not exists public.plan_resolutions (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  year smallint not null check (year between 2000 and 2100),
  note text not null check (char_length(trim(note)) between 1 and 60),
  created_at timestamptz not null default now(),
  primary key (user_id, year)
);
alter table public.plan_resolutions enable row level security;
drop policy if exists "plan resolutions: own read" on public.plan_resolutions;
create policy "plan resolutions: own read" on public.plan_resolutions for select to authenticated using (user_id = auth.uid());
drop policy if exists "plan resolutions: own insert" on public.plan_resolutions;
create policy "plan resolutions: own insert" on public.plan_resolutions for insert to authenticated with check (user_id = auth.uid());
revoke all on public.plan_resolutions from anon, authenticated;
grant select, insert (user_id, year, note) on public.plan_resolutions to authenticated;

-- 테스트용: 총 관리자와 시험용 계정(test1@test, test2@test)만 자기 한 줄을 지울 수 있어요.
-- 테스트 앱 「개발자 도구」에서만 불러요. 다른 사람 기록은 지울 수 없어요.
create or replace function public.dev_reset_my_resolution(p_year smallint) returns void
language plpgsql security definer set search_path = public as $$
declare em text;
begin
  if auth.uid() is null then raise exception 'NOT_ALLOWED'; end if;
  select lower(u.email) into em from auth.users u where u.id = auth.uid();
  if not (public.is_super_admin() or em in ('test1@test', 'test2@test')) then raise exception 'NOT_ALLOWED'; end if;
  delete from public.plan_resolutions where user_id = auth.uid() and year = p_year;
end $$;
revoke all on function public.dev_reset_my_resolution(smallint) from public, anon;
grant execute on function public.dev_reset_my_resolution(smallint) to authenticated;
