-- 기도와 말씀 · 대림절 따로 세기 고침 (2026-12-04 밤)
-- 앞 파일(advent-separate-2026-12-04.sql)은 "12월 5일 전에 읽은 누가복음"을 모두 예전 방식으로 인정해서,
-- 오늘(12월 4일) 통독 체크로 읽은 누가복음도 대림절에 들어갔어요.
-- 날짜 대신 "체크한 시각(created_at)"으로 나눠요: 기능을 올린 시각 전에 체크한 것만 예전 방식으로 인정해요.
-- 오늘 만든 함수만 바꾸고, 기존 함수와 데이터는 그대로예요.

create or replace function public.advent_legacy_before() returns timestamptz
language sql immutable as $$ select timestamptz '2026-12-04 21:10:00+09' $$;
grant execute on function public.advent_legacy_before() to authenticated;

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
   and (r.via = 'advent' or r.created_at < public.advent_legacy_before())
  where gm.group_id = p_group and pr.nickname is not null
  group by pr.id, pr.nickname
  order by 2 desc, 1;
end $function$;

create or replace function public.advent_today_readers_v2(p_group uuid)
returns integer
language plpgsql stable security definer set search_path to 'public' as $function$
begin
  if not public.can_view_group(p_group) then raise exception 'NOT_MEMBER'; end if;
  return (select count(distinct r.user_id)::int
          from readings r join group_members gm on gm.user_id = r.user_id
          where gm.group_id = p_group and r.book = 42 and r.read_on = app_today()
            and (r.via = 'advent' or r.created_at < public.advent_legacy_before()));
end $function$;
