-- ============================================================
-- TASK 1: ROW COUNT AND IMPORT VALIDATION
-- ============================================================

-- Row counts per table
SELECT 'batches'          AS table_name, COUNT(*) AS row_count FROM batches
UNION ALL SELECT 'courses',          COUNT(*) FROM courses
UNION ALL SELECT 'students',         COUNT(*) FROM students
UNION ALL SELECT 'enrollments',      COUNT(*) FROM enrollments
UNION ALL SELECT 'problems',         COUNT(*) FROM problems
UNION ALL SELECT 'test_cases',       COUNT(*) FROM test_cases
UNION ALL SELECT 'contests',         COUNT(*) FROM contests
UNION ALL SELECT 'contest_problems', COUNT(*) FROM contest_problems
UNION ALL SELECT 'submissions',      COUNT(*) FROM submissions
UNION ALL SELECT 'test_results',     COUNT(*) FROM test_results
UNION ALL SELECT 'sessions',         COUNT(*) FROM sessions
UNION ALL SELECT 'attendance',       COUNT(*) FROM attendance
UNION ALL SELECT 'regrade_requests', COUNT(*) FROM regrade_requests
UNION ALL SELECT 'plagiarism_flags', COUNT(*) FROM plagiarism_flags
UNION ALL SELECT 'raw_student_import', COUNT(*) FROM raw_student_import
UNION ALL SELECT 'operation_requests', COUNT(*) FROM operation_requests;

-- Expected vs actual row counts (from DATA_DICTIONARY.md)
-- batches:6, courses:10, students:320, enrollments:719, problems:67,
-- test_cases:330, contests:12, contest_problems:63, submissions:2501,
-- test_results:9673, sessions:48, attendance:2352, regrade_requests:80,
-- plagiarism_flags:60, raw_student_import:80, operation_requests:35

-- Distinct primary key counts
SELECT COUNT(DISTINCT batch_id)       AS distinct_batch_id       FROM batches;
SELECT COUNT(DISTINCT course_id)      AS distinct_course_id      FROM courses;
SELECT COUNT(DISTINCT student_id)     AS distinct_student_id     FROM students;
SELECT COUNT(DISTINCT enrollment_id)  AS distinct_enrollment_id  FROM enrollments;
SELECT COUNT(DISTINCT problem_id)     AS distinct_problem_id     FROM problems;
SELECT COUNT(DISTINCT test_case_id)   AS distinct_test_case_id   FROM test_cases;
SELECT COUNT(DISTINCT contest_id)     AS distinct_contest_id     FROM contests;
SELECT COUNT(DISTINCT submission_id)  AS distinct_submission_id  FROM submissions;
-- FINDING: submissions has 2500 distinct IDs but 2501 rows -> duplicate submission_id exists
SELECT COUNT(DISTINCT result_id)      AS distinct_result_id      FROM test_results;
SELECT COUNT(DISTINCT attendance_id)  AS distinct_attendance_id  FROM attendance;

-- NULL / blank checks on critical columns
SELECT COUNT(*) AS null_student_id    FROM students    WHERE student_id   IS NULL OR student_id   = '';
SELECT COUNT(*) AS null_student_email FROM students    WHERE email        IS NULL OR email        = '';
-- FINDING: 1 student with blank email (S0005)
SELECT COUNT(*) AS null_batch_id      FROM students    WHERE batch_id     IS NULL OR batch_id     = '';
-- FINDING: 1 student with NULL batch_id (S0059)
SELECT COUNT(*) AS null_submission_id FROM submissions WHERE submission_id IS NULL OR submission_id = '';
SELECT COUNT(*) AS null_score         FROM submissions WHERE score         IS NULL OR score        = '';

-- Empty table check
SELECT table_name, row_count
FROM (
    SELECT 'batches' AS table_name, COUNT(*) AS row_count FROM batches
    UNION ALL SELECT 'courses',   COUNT(*) FROM courses
    UNION ALL SELECT 'students',  COUNT(*) FROM students
)
WHERE row_count = 0;

/*
OBSERVATIONS:
- All 16 tables imported; row counts match DATA_DICTIONARY.md expectations
- submissions: 2501 rows but only 2500 distinct submission_ids (SUB000701 duplicated)
- students: 1 blank email (S0005), 1 with non-existent batch_id (S0059 -> B999)
- No completely empty tables found
*/
