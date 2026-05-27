-- ============================================================
-- TASK 6: STAGING REPAIR SCRIPTS
-- Do NOT modify original tables. Work on staging copies only.
-- ============================================================

-- Create staging copies
CREATE TABLE stg_submissions  AS SELECT * FROM submissions;
CREATE TABLE stg_problems     AS SELECT * FROM problems;
CREATE TABLE stg_attendance   AS SELECT * FROM attendance;
CREATE TABLE stg_enrollments  AS SELECT * FROM enrollments;
CREATE TABLE stg_contest_problems AS SELECT * FROM contest_problems;
CREATE TABLE stg_test_results AS SELECT * FROM test_results;
CREATE TABLE stg_regrade_requests AS SELECT * FROM regrade_requests;
CREATE TABLE stg_students     AS SELECT * FROM students;
CREATE TABLE rejected_records (
    source_table TEXT,
    record_id    TEXT,
    reason       TEXT,
    raw_data     TEXT
);


-- ============================================================
-- REPAIR 1: Negative score in submissions (SUB000056)
-- ============================================================

-- Before
SELECT submission_id, score FROM stg_submissions WHERE submission_id = 'SUB000056';

-- Fix: minimum valid score is 0
UPDATE stg_submissions
SET score = '0'
WHERE submission_id = 'SUB000056'
  AND CAST(score AS REAL) < 0;
-- WHERE clause is safe: targets only the single submission with that exact ID and a negative score

-- After
SELECT submission_id, score FROM stg_submissions WHERE submission_id = 'SUB000056';


-- ============================================================
-- REPAIR 2: Score exceeding max_score (SUB000103, score=999 > max=75)
-- ============================================================

-- Before
SELECT s.submission_id, s.score, p.max_score
FROM stg_submissions s
JOIN problems p ON s.problem_id = p.problem_id
WHERE s.submission_id = 'SUB000103';

-- Fix: cap score at max_score
UPDATE stg_submissions
SET score = (SELECT max_score FROM problems WHERE problem_id = stg_submissions.problem_id)
WHERE submission_id = 'SUB000103'
  AND CAST(score AS REAL) > (
      SELECT CAST(max_score AS REAL) FROM problems WHERE problem_id = stg_submissions.problem_id
  );
-- WHERE clause is safe: targets only submission SUB000103 when its score exceeds the problem maximum

-- After
SELECT s.submission_id, s.score, p.max_score
FROM stg_submissions s
JOIN problems p ON s.problem_id = p.problem_id
WHERE s.submission_id = 'SUB000103';


-- ============================================================
-- REPAIR 3: Invalid submission status (SUB000208, status='OK')
-- ============================================================

-- Before
SELECT submission_id, status FROM stg_submissions WHERE submission_id = 'SUB000208';

UPDATE stg_submissions
SET status = 'Accepted'
WHERE submission_id = 'SUB000208'
  AND status = 'OK';
-- WHERE clause is safe: targets only that submission with the exact non-standard value

-- After
SELECT submission_id, status FROM stg_submissions WHERE submission_id = 'SUB000208';


-- ============================================================
-- REPAIR 4: Non-standard test_result status ('Correct' → 'Passed')
-- ============================================================

-- Before
SELECT COUNT(*) AS correct_count FROM stg_test_results WHERE result_status = 'Correct';

UPDATE stg_test_results
SET result_status = 'Passed'
WHERE result_status = 'Correct';
-- WHERE clause is safe: only rows with the non-standard alias are changed

-- After
SELECT COUNT(*) AS correct_count FROM stg_test_results WHERE result_status = 'Correct';


-- ============================================================
-- REPAIR 5: Duplicate contest_problem row (CT001, P0066)
-- ============================================================

-- Before
SELECT rowid, contest_id, problem_id, problem_order
FROM stg_contest_problems
WHERE contest_id = 'CT001' AND problem_id = 'P0066';

-- Delete the duplicate (keep the lower rowid)
DELETE FROM stg_contest_problems
WHERE contest_id = 'CT001'
  AND problem_id = 'P0066'
  AND rowid NOT IN (
      SELECT MIN(rowid)
      FROM stg_contest_problems
      WHERE contest_id = 'CT001' AND problem_id = 'P0066'
  );
-- WHERE clause is safe: scoped to exact composite key, keeps one row via MIN(rowid)

-- After
SELECT contest_id, problem_id, COUNT(*) FROM stg_contest_problems
WHERE contest_id = 'CT001' AND problem_id = 'P0066'
GROUP BY contest_id, problem_id;


-- ============================================================
-- REPAIR 6: Orphan attendance rows (student_id = S9999)
-- ============================================================

-- Before
SELECT attendance_id, student_id FROM stg_attendance WHERE student_id = 'S9999';

-- Move to rejected_records before deleting
INSERT INTO rejected_records (source_table, record_id, reason, raw_data)
SELECT 'attendance', attendance_id, 'student_id S9999 does not exist',
       attendance_id || '|' || session_id || '|' || student_id || '|' || attendance_status
FROM stg_attendance WHERE student_id = 'S9999';

DELETE FROM stg_attendance WHERE student_id = 'S9999';
-- WHERE clause is safe: only rows referencing the known ghost student are deleted

-- After
SELECT COUNT(*) FROM stg_attendance WHERE student_id = 'S9999';


-- ============================================================
-- REPAIR 7: Orphan enrollment rows (student S9999, course C999)
-- ============================================================

-- Before
SELECT enrollment_id, student_id, course_id FROM stg_enrollments
WHERE student_id = 'S9999' OR course_id = 'C999';

INSERT INTO rejected_records (source_table, record_id, reason, raw_data)
SELECT 'enrollments', enrollment_id,
       CASE WHEN student_id = 'S9999' THEN 'student_id S9999 does not exist'
            ELSE 'course_id C999 does not exist' END,
       enrollment_id || '|' || student_id || '|' || course_id
FROM stg_enrollments WHERE student_id = 'S9999' OR course_id = 'C999';

DELETE FROM stg_enrollments WHERE student_id = 'S9999' OR course_id = 'C999';

-- After
SELECT COUNT(*) FROM stg_enrollments WHERE student_id = 'S9999' OR course_id = 'C999';


-- ============================================================
-- REPAIR 8: Temporal fix for regrade RG0019 (resolved_at < requested_at)
-- ============================================================

-- Before
SELECT request_id, requested_at, resolved_at FROM stg_regrade_requests WHERE request_id = 'RG0019';

-- Nullify the impossible resolved_at date; requires manual re-entry of correct date
UPDATE stg_regrade_requests
SET resolved_at = NULL
WHERE request_id = 'RG0019'
  AND resolved_at < requested_at;
-- WHERE clause is safe: targets only this request when the temporal violation is confirmed

-- After
SELECT request_id, requested_at, resolved_at FROM stg_regrade_requests WHERE request_id = 'RG0019';
