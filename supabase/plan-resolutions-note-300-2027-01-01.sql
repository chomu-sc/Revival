-- 통독 각오 칸 늘리기 (2027-01-01): 나에게 쓰는 한 줄 → 통독 각오, 60자 → 300자
-- 글자 수 제한만 넓혀요. 기존 데이터는 그대로예요.
alter table public.plan_resolutions drop constraint if exists plan_resolutions_note_check;
alter table public.plan_resolutions add constraint plan_resolutions_note_check check (char_length(trim(note)) between 1 and 300);
