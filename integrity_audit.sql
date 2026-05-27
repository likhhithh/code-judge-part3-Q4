-- ============================================================
-- TASK 2: PRIMARY KEY AND UNIQUENESS AUDIT
-- ============================================================

-- Duplicate primary key values
SELECT submission_id, COUNT(*) AS cnt
FROM submissions
GROUP BY submission_id HAVING cnt > 1;
-- RESULT: SUB000701 appears 2 times -> FAIL

SELECT student_id, COUNT(*) AS cnt
FROM students
GROUP BY student_id HAVING cnt > 1;
-- RESULT: 0 duplicates -> PASS

SELECT enrollment_id, COUNT(*) AS cnt
FROM enrollments
GROUP BY enrollment_id HAVING cnt > 1;
-- RESULT: 0 duplicates -> PASS

SELECT result_id, COUNT(*) AS cnt
FROM test_results
GROUP BY result_id HAVING cnt > 1;
-- RESULT: 0 duplicates -> PASS

SELECT attendance_id, COUNT(*) AS cnt
FROM attendance
GROUP BY attendance_id HAVING cnt > 1;
-- RESULT: 0 duplicates -> PASS

-- Duplicate candidate key: roll_number in students
SELECT roll_number, COUNT(*) AS cnt
FROM students
GROUP BY roll_number HAVING cnt > 1;
-- RESULT: CJ250120 appears for S0120 (Rohan Gupta) and S0121 (Amit Reddy) -> FAIL

-- Duplicate candidate key: email in students
SELECT email, COUNT(*) AS cnt
FROM students
GROUP BY email HAVING cnt > 1;
-- RESULT: 0 -> PASS

-- Duplicate enrollment: student + course
SELECT student_id, course_id, COUNT(*) AS cnt
FROM enrollments
GROUP BY student_id, course_id HAVING cnt > 1;
-- RESULT: S0001 + C006 appears twice -> FAIL

-- Duplicate contest-problem mapping
SELECT contest_id, problem_id, COUNT(*) AS cnt
FROM contest_problems
GROUP BY contest_id, problem_id HAVING cnt > 1;
-- RESULT: CT001 + P0066 appears twice -> FAIL

-- Duplicate test result: submission + test_case
SELECT submission_id, test_case_id, COUNT(*) AS cnt
FROM test_results
GROUP BY submission_id, test_case_id HAVING cnt > 1;
-- RESULT: SUB000025 + TC00195 appears twice -> FAIL

-- Duplicate attendance: session + student
SELECT session_id, student_id, COUNT(*) AS cnt
FROM attendance
GROUP BY session_id, student_id HAVING cnt > 1;
-- RESULT: (SES0002, S0177) and (SES0035, S0001) each appear twice -> FAIL

/*
SUMMARY:
- submission_id PK: FAIL (SUB000701)
- student_id PK: PASS
- roll_number uniqueness: FAIL (CJ250120 for S0120, S0121)
- email uniqueness: PASS
- enrollment composite: FAIL (S0001 + C006)
- contest_problem composite: FAIL (CT001 + P0066)
- test_result composite: FAIL (SUB000025 + TC00195)
- attendance composite: FAIL (SES0002+S0177, SES0035+S0001)
*/


-- ============================================================
-- TASK 3: FOREIGN KEY AND RELATIONSHIP AUDIT
-- ============================================================

-- Students referencing non-existent batches
SELECT s.student_id, s.batch_id
FROM students s
WHERE s.batch_id NOT IN (SELECT batch_id FROM batches)
  AND s.batch_id IS NOT NULL AND s.batch_id <> '';
-- RESULT: S0059 -> B999 (does not exist) -> FAIL

-- Enrollments referencing non-existent students
SELECT e.enrollment_id, e.student_id
FROM enrollments e
WHERE e.student_id NOT IN (SELECT student_id FROM students);
-- RESULT: E00718 -> S9999 -> FAIL

-- Enrollments referencing non-existent courses
SELECT e.enrollment_id, e.course_id
FROM enrollments e
WHERE e.course_id NOT IN (SELECT course_id FROM courses);
-- RESULT: E00719 -> C999 -> FAIL

-- Problems referencing non-existent courses
SELECT p.problem_id, p.course_id
FROM problems p
WHERE p.course_id NOT IN (SELECT course_id FROM courses);
-- RESULT: P0036 -> C999 -> FAIL

-- Test cases referencing non-existent problems
SELECT t.test_case_id, t.problem_id
FROM test_cases t
WHERE t.problem_id NOT IN (SELECT problem_id FROM problems);
-- RESULT: TC00026 -> P9999 -> FAIL

-- Submissions referencing non-existent students
SELECT s.submission_id, s.student_id
FROM submissions s
WHERE s.student_id NOT IN (SELECT student_id FROM students);
-- RESULT: SUB000013 -> S9999 -> FAIL

-- Submissions referencing non-existent problems
SELECT s.submission_id, s.problem_id
FROM submissions s
WHERE s.problem_id NOT IN (SELECT problem_id FROM problems);
-- RESULT: SUB000038 -> P9999 -> FAIL

-- Test results referencing non-existent submissions
SELECT t.result_id, t.submission_id
FROM test_results t
WHERE t.submission_id NOT IN (SELECT submission_id FROM submissions);
-- RESULT: R0000012 -> SUB999999 -> FAIL

-- Test results referencing non-existent test cases
SELECT t.result_id, t.test_case_id
FROM test_results t
WHERE t.test_case_id NOT IN (SELECT test_case_id FROM test_cases);
-- RESULT: R0000025 -> TC99999 -> FAIL

-- Attendance referencing non-existent sessions
SELECT a.attendance_id, a.session_id
FROM attendance a
WHERE a.session_id NOT IN (SELECT session_id FROM sessions);
-- RESULT: A000032 -> SES9999 -> FAIL

-- Attendance referencing non-existent students
SELECT a.attendance_id, a.student_id
FROM attendance a
WHERE a.student_id NOT IN (SELECT student_id FROM students);
-- RESULT: A000018, A000068, A000104, A000176, A000227, A000257 all -> S9999 -> FAIL

-- Regrade requests referencing non-existent submissions
SELECT r.request_id, r.submission_id
FROM regrade_requests r
WHERE r.submission_id NOT IN (SELECT submission_id FROM submissions);
-- RESULT: RG0006 -> SUB999999 -> FAIL

-- Contest problems referencing non-existent contests
SELECT cp.contest_id, cp.problem_id
FROM contest_problems cp
WHERE cp.contest_id NOT IN (SELECT contest_id FROM contests);
-- RESULT: CT999 -> P0001 -> FAIL

-- Contest problems referencing non-existent problems
SELECT cp.contest_id, cp.problem_id
FROM contest_problems cp
WHERE cp.problem_id NOT IN (SELECT problem_id FROM problems);
-- RESULT: CT001 -> P9999 -> FAIL

/*
ALL FK CHECKS: FAIL across all tables
Every table has at least one orphaned record pointing to a ghost ID (S9999, P9999, etc.)
*/
