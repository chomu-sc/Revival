-- 기도와 말씀 · 계정 보호 강화 (2026-11-28)
-- 지금 운영 DB에 빠져 있는 보호를 더해요. 기존 데이터는 지우거나 바꾸지 않아요. 여러 번 실행해도 괜찮아요.

-- 1) 미리보기 계정(sam@ple): API로 직접 불러도 비밀번호·이메일을 바꿀 수 없게
--    (지금은 앱 화면에서만 막고 있어요)
create or replace function public.protect_sample_account() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if lower(old.email) = 'sam@ple'
     and (new.encrypted_password is distinct from old.encrypted_password or new.email is distinct from old.email) then
    raise exception 'SAMPLE_ACCOUNT';
  end if;
  return new;
end $$;
revoke all on function public.protect_sample_account() from public, anon, authenticated;
create or replace trigger protect_sample_account before update on auth.users
for each row execute function public.protect_sample_account();

-- 2) 미리보기 계정 별명도 본인이 바꿀 수 없게 (관리자가 SQL로 바꾸는 건 가능)
create or replace function public.protect_sample_profile() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.nickname is distinct from old.nickname and auth.uid() = old.id
     and exists (select 1 from auth.users u where u.id = old.id and lower(u.email) = 'sam@ple') then
    raise exception 'SAMPLE_ACCOUNT';
  end if;
  return new;
end $$;
revoke all on function public.protect_sample_profile() from public, anon, authenticated;
create or replace trigger protect_sample_profile before update on public.profiles
for each row execute function public.protect_sample_profile();

-- 3) 탈퇴: 미리보기 계정은 탈퇴할 수 없게 (나머지는 지금과 똑같이 비밀번호를 서버에서 확인)
create or replace function public.delete_my_account(p_password text) returns void
language plpgsql security definer set search_path = public, extensions as $$
declare enc text; em text;
begin
  if auth.uid() is null then raise exception 'NOT_ALLOWED'; end if;
  if public.is_super_admin() then raise exception 'SUPER_ADMIN'; end if;
  select u.encrypted_password, u.email into enc, em from auth.users u where u.id = auth.uid();
  if lower(coalesce(em, '')) = 'sam@ple' then raise exception 'SAMPLE_ACCOUNT'; end if;
  if enc is null or enc = '' or extensions.crypt(coalesce(p_password, ''), enc) <> enc then
    raise exception 'BAD_PASSWORD';
  end if;
  delete from auth.users where id = auth.uid();
end $$;
revoke all on function public.delete_my_account(text) from public, anon;
grant execute on function public.delete_my_account(text) to authenticated;

-- 4) 앱이 더 이상 쓰지 않는 옛 문의 함수(admin_inquiries, 이메일을 돌려줌)는 아무도 못 부르게
--    (앱은 admin_inquiries_v2를 써요. 함수 안에서도 총 관리자만 통과하지만, 열어 둘 이유가 없어요)
revoke all on function public.admin_inquiries() from public, anon, authenticated;

-- 확인: 아래 결과에 protect_sample_account, protect_sample_profile 두 줄이 나오면 적용된 거예요
select tgname from pg_trigger where tgname like 'protect_sample%';
