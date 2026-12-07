-- 교육·훈련 테이블 생성 (Supabase 대시보드 > SQL Editor 에서 1회 실행)
create table if not exists public.trainings (
  id          bigint generated always as identity primary key,
  icon        text,
  name        text not null,
  org         text,            -- 주관 기관
  start_ym    text,            -- 'YYYY.MM'
  end_ym      text,            -- 비우면 '진행 중'
  duration    text,            -- 예: '6주', '120시간'
  status      text,            -- 수료 / 진행 중 / 이수
  detail      text,
  tags        text,            -- 쉼표 구분 관련 스킬
  sort_order  int  not null default 0
);

alter table public.trainings enable row level security;

-- 기존 테이블(educations 등)과 동일하게 anon 키로 읽기/쓰기 허용
-- (기존 테이블 정책이 다르면 그에 맞춰 수정하세요)
create policy "trainings_anon_all" on public.trainings
  for all to anon using (true) with check (true);
