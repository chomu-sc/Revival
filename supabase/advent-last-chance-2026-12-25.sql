-- 기도와 말씀 · 대림절 지난 장을 12월 26일까지 챌린지에 넣기 (2026-12-25)
-- 성탄 뒤 이틀(12/25~26) 동안 대림절 달력에서 체크한 지난 장도 「함께 읽는 사람들」에 세요.
-- 함수 하나의 날짜 끝만 12/24 → 12/26으로 바꿔요. 데이터와 다른 함수는 그대로예요.
-- 앱(1.3.6)의 adventInfo().last(12-26)와 같은 기준이에요.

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
   and r.read_on between make_date(p_year, 12, 1) and make_date(p_year, 12, 26)
   and (r.via = 'advent' or r.created_at < public.advent_legacy_before())
  where gm.group_id = p_group and pr.nickname is not null
  group by pr.id, pr.nickname
  order by 2 desc, 1;
end $function$;
