-- ============================================================
-- 보안 강화: 방문자(anon)는 읽기만, 관리자(로그인한 계정)만 쓰기
--
-- ⚠️ 실행 순서 (이 순서를 지켜주세요)
--  1) 새 어드민(로그인 화면 포함)을 배포한다
--  2) Supabase 대시보드 > Authentication > Users > "Add user" 로
--     관리자 이메일/비밀번호 계정을 만들고 (Auto Confirm User 체크)
--     새 어드민에서 로그인이 되는지 확인한다
--  3) Authentication > Sign In / Providers > Email 에서
--     "Allow new users to sign up" 을 끈다 (아무나 가입하지 못하게)
--  4) 그 다음에 이 SQL을 SQL Editor 에서 실행한다
--     (실행 즉시, 예전 어드민(로그인 없는 버전)은 저장이 안 됩니다)
--  이 SQL 전에 supabase_trainings.sql / supabase_hero.sql /
--  supabase_career_toggle.sql 을 먼저 실행해 테이블이 있어야 합니다.
-- ============================================================
do $$
declare
  t text;
  pol record;
  tables text[] := array[
    'educations','trainings','skills','tools','certifications',
    'careers','career_items','projects','project_tags','project_sections',
    'project_images','project_links','publications','publication_sections','site_hero'
  ];
begin
  foreach t in array tables loop
    if to_regclass('public.' || t) is null then
      raise notice '테이블 % 없음 — 건너뜀', t;
      continue;
    end if;
    execute format('alter table public.%I enable row level security', t);
    for pol in select policyname from pg_policies where schemaname='public' and tablename=t loop
      execute format('drop policy %I on public.%I', pol.policyname, t);
    end loop;
    execute format('create policy "public_read" on public.%I for select to anon, authenticated using (true)', t);
    execute format('create policy "admin_write" on public.%I for all to authenticated using (true) with check (true)', t);
  end loop;
end $$;

-- 이미지 저장소(Storage) 'portfolio' 버킷: 읽기는 공개 URL 그대로, 업로드/삭제는 로그인한 관리자만
do $$
declare pol record;
begin
  for pol in
    select policyname from pg_policies
    where schemaname='storage' and tablename='objects'
      and (coalesce(qual,'') like '%portfolio%' or coalesce(with_check,'') like '%portfolio%')
  loop
    execute format('drop policy %I on storage.objects', pol.policyname);
  end loop;
end $$;

create policy "portfolio_public_read" on storage.objects
  for select to anon, authenticated using (bucket_id = 'portfolio');
create policy "portfolio_admin_write" on storage.objects
  for all to authenticated using (bucket_id = 'portfolio') with check (bucket_id = 'portfolio');
