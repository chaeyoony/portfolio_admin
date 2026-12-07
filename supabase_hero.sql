-- 소개(Hero) 테이블 — Supabase SQL Editor 에서 1회 실행
create table if not exists public.site_hero (
  id               int primary key default 1 check (id = 1),   -- 항상 한 줄만
  name             text not null,
  subtitle         text,
  badges           jsonb not null default '[]',   -- [{"color":"blue","text":"..."}]
  quote_title      text,
  quote_paragraphs jsonb not null default '[]'    -- ["문단1","문단2"]
);

alter table public.site_hero enable row level security;
create policy "site_hero_anon_all" on public.site_hero
  for all to anon using (true) with check (true);

-- 현재 사이트에 게시된 소개 문구로 초기값 입력
insert into public.site_hero (id, name, subtitle, badges, quote_title, quote_paragraphs) values (
  1, '김채윤', '데이터사이언티스트로 성장 중 · 사회이슈 데이터 분석',
  '[{"color":"blue","text":"📊 SQL · Python · R"},{"color":"green","text":"🏢 5년 경력 (2021~현재)"},{"color":"purple","text":"🎓 데이터사이언스학과 석사과정"}]',
  '고민하며, 자신의 속도대로 나아가는 것을 중요하게 생각합니다.',
  '["누군가에게 따뜻함을 전하는 것이 좋아 한 때 호텔리어를 꿈꿨고, 따뜻함을 전하는 대상에 대해 고민하다 인권 관련 일을 시작했습니다.","사람들은 어떤 생각을 하고, 어떻게 행동하는지를 알고 싶어 데이터 분석을 공부했습니다. 사회문제를 데이터로 파악하고 해석하는 것을 좋아하고, 텍스트 마이닝, 자연어 처리, 빅데이터 분석에 관심이 있습니다."]'
) on conflict (id) do nothing;
