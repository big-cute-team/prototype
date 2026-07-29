-- 2026-07-29 ERD ↔ Supabase 정합 (dev/prod 스키마 맞추기)
-- ERD·Supabase 비교에서 나온 차이를 반영한다. Supabase·RDS 양쪽에 적용(멱등).
-- 이미 반영된 컬럼은 IF NOT EXISTS / 조건부라 스킵된다.
-- 20260729_kan315_subject_fk_only.sql 뒤에 적용한다(3컬럼 DROP 후 주체 FK만 rename).

-- 1) 이슈 주체 FK 이름 정정: subject_figure_id → figure_id
--    (FK는 참조 PK 단수형 그대로 쓰는 컨벤션 — figures.figure_id → figure_id)
--    Supabase엔 subject_figure_id가 있어 RENAME, 아직 컬럼이 없는 DB(미배포 RDS)엔 ADD.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns
             WHERE table_name = 'article_summaries' AND column_name = 'subject_figure_id') THEN
    ALTER TABLE article_summaries RENAME COLUMN subject_figure_id TO figure_id;
  ELSIF NOT EXISTS (SELECT 1 FROM information_schema.columns
                    WHERE table_name = 'article_summaries' AND column_name = 'figure_id') THEN
    ALTER TABLE article_summaries ADD COLUMN figure_id BIGINT REFERENCES figures(figure_id);
  END IF;
END $$;

-- 2) debate_votes 최초 투표 시각(created_at) — ERD엔 있고 DB엔 없던 컬럼
ALTER TABLE debate_votes
  ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ NOT NULL DEFAULT now();

-- 3) RDS 캐치업 — 아래는 Supabase엔 이미 있음(스킵), 미배포 RDS엔 추가.
ALTER TABLE figures
  ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  ADD COLUMN IF NOT EXISTS is_deleted BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS image_url  TEXT;

ALTER TABLE card_news_publications
  ADD COLUMN IF NOT EXISTS r2_prefix TEXT;
