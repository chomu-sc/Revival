-- 기도와 말씀 · 대림절 예전 기록 기준 시각을 실제 앱 반영 때로 옮기기 (2026-12-12)
-- 실제 앱(v1.3.1)은 대림절 화면에서 체크해도 via 표시를 남기지 않아요.
-- 실제 앱을 v1.3.2로 올릴 때 그 전에 체크한 누가복음이 챌린지에서 빠지지 않도록,
-- 기준 시각을 2026-12-13 03:00 (KST, 앱 날짜가 바뀌는 시각)으로 옮겨요.
-- 함수 하나만 바꿔요. 데이터와 다른 함수는 그대로예요. 앱의 ADVENT_LEGACY_BEFORE도 같은 시각이에요.

create or replace function public.advent_legacy_before() returns timestamptz
language sql immutable as $$ select timestamptz '2026-12-13 03:00:00+09' $$;
grant execute on function public.advent_legacy_before() to authenticated;
