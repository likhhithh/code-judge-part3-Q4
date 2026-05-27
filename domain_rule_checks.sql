-- ============================================================
-- TASK 4: DOMAIN AND RULE VALIDATION
-- ============================================================

-- Negative scores in submissions
SELECT submission_id, score
FROM submissions
WHERE CAST(score AS REAL) < 0;
-- RESULT: SUB000056 has score = -10

-- Scores greater than problem max_score
SELECT s.submission_id, s.score, p.max_score, p.problem_id
FROM submissions s
JOIN problems p ON s.problem_id = p.problem_id
WHERE CAST(s.score AS REAL) > CAST(p.max_score AS REAL);
-- RESULT: SUB000103 score=999, max_score=75

-- Invalid difficulty values (expected: Easy, Medium, Hard)
SELECT problem_id, difficulty
FROM problems
WHERE difficulty NOT IN ('Easy', 'Medium', 'Hard');
-- RESULT: P0010 has difficulty = 'Very Hard'

-- Invalid submission status values
SELECT submission_id, status
FROM submissions
WHERE status NOT IN ('Accepted', 'Wrong Answer', 'Time Limit Exceeded',
                     'Runtime Error', 'Compilation Error', 'Partial');
-- RESULT: SUB000208 has status = 'OK'

-- Invalid test_result status values (expected: Passed, Failed, Time Limit Exceeded, Runtime Error, Skipped)
SELECT result_id, result_status
FROM test_results
WHERE result_status NOT IN ('Passed', 'Failed', 'Time Limit Exceeded', 'Runtime Error', 'Skipped');
-- RESULT: Multiple rows with result_status = 'Correct' (non-standard alias)

SELECT COUNT(*) AS correct_status_count
FROM test_results WHERE result_status = 'Correct';

-- Invalid attendance status values (expected: Present, Absent, Late)
SELECT attendance_id, attendance_status
FROM attendance
WHERE attendance_status NOT IN ('Present', 'Absent', 'Late');
-- RESULT: All attendance values are lowercase (present/absent/late) + 1 'joined' value

SELECT COUNT(*) AS lowercase_attendance FROM attendance
WHERE attendance_status IN ('present', 'absent', 'late');

SELECT attendance_id, attendance_status FROM attendance
WHERE attendance_status = 'joined';

-- Invalid contest status values (expected: Upcoming, Active, Completed, Cancelled)
SELECT contest_id, contest_status
FROM contests
WHERE contest_status NOT IN ('Upcoming', 'Active', 'Completed', 'Cancelled');
-- RESULT: All contest statuses are non-standard: published/completed/scheduled/done

-- Invalid operation_requests approval_status (expected: Pending, Approved, Rejected, Executed)
SELECT operation_id, approval_status
FROM operation_requests
WHERE approval_status NOT IN ('Pending', 'Approved', 'Rejected', 'Executed');
-- RESULT: All values are lowercase: pending/approved/rejected

-- Contest end_time before start_time
SELECT contest_id, start_time, end_time
FROM contests
WHERE end_time < start_time;
-- RESULT: CT005 end_time 11:00 is before start_time 12:00

-- Regrade resolved_at before requested_at
SELECT request_id, requested_at, resolved_at
FROM regrade_requests
WHERE resolved_at IS NOT NULL
  AND resolved_at <> ''
  AND resolved_at < requested_at;
-- RESULT: RG0019 resolved_at (2025-03-29) before requested_at (2025-03-30)

-- Regrade requests with empty resolved_at but non-pending status
SELECT request_id, request_status, resolved_at
FROM regrade_requests
WHERE request_status IN ('resolved', 'closed', 'Resolved', 'Closed')
  AND (resolved_at IS NULL OR resolved_at = '');

-- Operation executed_at before requested_at
SELECT operation_id, requested_at, executed_at
FROM operation_requests
WHERE executed_at IS NOT NULL
  AND executed_at <> ''
  AND executed_at < requested_at;
-- RESULT: OP0011 executed_at (2025-06-11) before requested_at (2025-06-12)

-- NULL/blank in mandatory columns
SELECT student_id FROM students WHERE full_name IS NULL OR full_name = '';
SELECT student_id FROM students WHERE email    IS NULL OR email    = '';
-- RESULT: S0005 has blank email

SELECT problem_id FROM problems WHERE title IS NULL OR title = '';
SELECT problem_id FROM problems WHERE max_score IS NULL OR max_score = '';

SELECT submission_id FROM submissions WHERE language IS NULL OR language = '';
SELECT submission_id FROM submissions WHERE submitted_at IS NULL OR submitted_at = '';

-- Invalid language values in submissions
SELECT DISTINCT language FROM submissions ORDER BY language;
-- Review output for unexpected values

-- Awarded points in test_results cannot be negative
SELECT result_id, awarded_points
FROM test_results
WHERE CAST(awarded_points AS REAL) < 0;

/*
SUMMARY OF DOMAIN VIOLATIONS:
1.  SUB000056: score = -10 (negative)
2.  SUB000103: score = 999 > max_score 75
3.  P0010: difficulty = 'Very Hard' (not in allowed set)
4.  SUB000208: status = 'OK' (not in allowed set)
5.  test_results: 'Correct' used instead of 'Passed'
6.  attendance: all values lowercase; 'joined' is non-standard
7.  contests: statuses are non-standard (published/done/scheduled)
8.  operation_requests: statuses are lowercase
9.  CT005: end_time < start_time
10. RG0019: resolved_at < requested_at
11. OP0011: executed_at < requested_at
12. S0005: blank email
*/
