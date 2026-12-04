-- 기도와 말씀 · 대림절 챌린지를 통독 체크와 따로 세기 (2026-12-04)
-- 더하기만 해요: 칸 하나, 함수 셋을 새로 만들어요. 기존 함수(advent_board, advent_today_readers)와 데이터는 그대로예요.
-- 실제 앱은 계속 옛 함수를 쓰고, 테스트 앱(v1.3.2-beta.3~)만 _v2 함수를 써요.

-- 1) 읽은 장이 어디서 체크됐는지. 'advent' = 대림절 화면, null = 통독 체크(예전 기록 포함)
alter table public.readings add column if not exists via text;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'readings_via_check') then
    alter table public.readings add constraint readings_via_check check (via is null or via = 'advent');
  end if;
end $$;

-- 2) 이 날짜(앱 기준 날짜) 전에 읽은 누가복음은 예전처럼 모두 챌린지에 넣어요. 이미 쌓인 기록을 지키려고요.
--    실제 앱에 반영하는 날, 앱의 ADVENT_LEGACY_UNTIL과 함께 그 배포일로 바꿔요.
create or replace function public.advent_legacy_until() returns date
language sql immutable as $$ select date '2026-12-05' $$;
grant execute on function public.advent_legacy_until() to authenticated;

-- 3) 함께 읽는 사람들 (대림절 화면에서 체크한 장만)
create or replace function public.advent_board_v2(p_group uuid, p_year integer)
returns table(nickname text, done integer, is_me boolean)
language plpgsql stable security definer set search_path to 'public' as $function$
begin
  if not public.can_view_group(p_group) then raise exception 'NOT_MEMBER'; end if;
  if p_year is null or p_year < 2000 or p_year > 2100 then raise exception 'BAD_YEAR'; end if;
  return query
  select pr.nickname, count(distinct r.chapter)::int, pr.id = auth.uid()
  from group_members gm
  join profiles pr on pr.id = gm.user_id
  join readings r on r.user_id = pr.id and r.book = 42
   and r.read_on between make_date(p_year, 12, 1) and make_date(p_year, 12, 24)
   and (r.via = 'advent' or r.read_on < public.advent_legacy_until())
  where gm.group_id = p_group and pr.nickname is not null
  group by pr.id, pr.nickname
  order by 2 desc, 1;
end $function$;
revoke all on function public.advent_board_v2(uuid, integer) from public, anon;
grant execute on function public.advent_board_v2(uuid, integer) to authenticated;

-- 4) 오늘 대림절 장을 읽은 사람 수 (숫자만)
create or replace function public.advent_today_readers_v2(p_group uuid)
returns integer
language plpgsql stable security definer set search_path to 'public' as $function$
begin
  if not public.can_view_group(p_group) then raise exception 'NOT_MEMBER'; end if;
  return (select count(distinct r.user_id)::int
          from readings r join group_members gm on gm.user_id = r.user_id
          where gm.group_id = p_group and r.book = 42 and r.read_on = app_today()
            and (r.via = 'advent' or r.read_on < public.advent_legacy_until()));
end $function$;
revoke all on function public.advent_today_readers_v2(uuid) from public, anon;
grant execute on function public.advent_today_readers_v2(uuid) to authenticated;
