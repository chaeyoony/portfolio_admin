-- 경력 토글(기본 펼침 여부) 컬럼 추가 — Supabase SQL Editor 에서 1회 실행
alter table public.careers add column if not exists is_open boolean not null default false;
-- 현재 가장 위(최신) 경력 1개를 기본 펼침으로 설정
update public.careers set is_open = true
where id = (select id from public.careers order by sort_order limit 1);
