-- KAN-315: 이슈 주체를 대표 인물 FK 하나로만 저장한다.
--
-- 배경: subject_type/subject_name/subject_mention은 plick-ai 원값(LLM 판단)을 그대로
-- 담던 컬럼인데, admin 어디에서도 읽지 않고(write-only) 임베딩 입력에도 안 들어간다.
-- 대표 주체 선정은 본문 사전매칭(matchAliasRows) + 여러 명일 때 plick-ai 주체명으로
-- admin이 정하고, 미매칭 인물 표기는 unmatched_keywords가 담당한다.
-- → 읽는 소비자가 있는 주체 FK(subject_figure_id, 이후 figure_id로 rename)만 남기고 3컬럼 제거.
--
-- 되돌리기 어려운 컬럼 삭제(데이터 소실). chk_as_subject_type CHECK 제약은 컬럼과 함께 자동 삭제.

ALTER TABLE article_summaries
  DROP COLUMN IF EXISTS subject_type,
  DROP COLUMN IF EXISTS subject_name,
  DROP COLUMN IF EXISTS subject_mention;
