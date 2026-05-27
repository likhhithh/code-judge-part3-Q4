# Repair Plan — Data Integrity Issues

## Issue Categories and Actions

---

### 1. Duplicate Primary Keys

**Issue:** `submission_id = SUB000701` appears twice with different student_ids (S0054, S0248).  
**Action:** Ask for manual verification — both rows have the same timestamp and score. One is likely a duplicate insert; the correct student_id must be confirmed from logs before deletion.

**Issue:** `roll_number = CJ250120` assigned to both S0120 (Rohan Gupta) and S0121 (Amit Reddy).  
**Action:** Ask for manual verification — one roll number was likely assigned in error during data entry. Admin must confirm which student owns the roll number.

---

### 2. Duplicate Composite Keys

**Issue:** Enrollment `(S0001, C006)` is duplicated — enrollment_ids E00XXX (two rows).  
**Action:** Delete the duplicate enrollment record (keep the earlier `enrolled_on` date, remove the later one).

**Issue:** Contest-problem mapping `(CT001, P0066)` duplicated in `contest_problems`.  
**Action:** Delete the duplicate row — it is a pure mapping table with no additional columns to distinguish rows.

**Issue:** Test result `(SUB000025, TC00195)` duplicated.  
**Action:** Delete the duplicate — keep the row with the valid `awarded_points`, remove the other.

**Issue:** Attendance `(SES0002, S0177)` and `(SES0035, S0001)` each duplicated.  
**Action:** Delete one duplicate per pair — a student can only have one attendance record per session.

---

### 3. Foreign Key Violations (Ghost IDs)

| Record | Table | Bad FK | Action |
|--------|-------|--------|--------|
| S0059 | students | batch_id = B999 | Move to staging table; request correct batch from admin |
| E00718 | enrollments | student_id = S9999 | Move to staging table; ghost student |
| E00719 | enrollments | course_id = C999 | Move to staging table; ghost course |
| P0036 | problems | course_id = C999 | Move to staging table |
| TC00026 | test_cases | problem_id = P9999 | Move to staging table |
| SUB000013 | submissions | student_id = S9999 | Move to staging table |
| SUB000038 | submissions | problem_id = P9999 | Move to staging table |
| R0000012 | test_results | submission_id = SUB999999 | Delete — test result is meaningless without a submission |
| R0000025 | test_results | test_case_id = TC99999 | Delete — test result is meaningless without a test case |
| A000032 | attendance | session_id = SES9999 | Delete — cannot link attendance to non-existent session |
| A000018, A000068, A000104, A000176, A000227, A000257 | attendance | student_id = S9999 | Delete — ghost student |
| RG0006 | regrade_requests | submission_id = SUB999999 | Move to staging table |
| (CT999, P0001) | contest_problems | contest_id = CT999 | Delete — ghost contest |
| (CT001, P9999) | contest_problems | problem_id = P9999 | Delete — ghost problem |

**General rule for ghost FK records:** Move to a `rejected_records` staging table where the parent may be recoverable; delete where the record is entirely meaningless (e.g., test_results for non-existent submissions).

---

### 4. Domain Value Violations

**Issue:** `SUB000056` score = -10.  
**Action:** Correct the value to 0 (minimum valid score). A negative score is physically impossible in this system.

**Issue:** `SUB000103` score = 999 but max_score for its problem = 75.  
**Action:** Correct to 75 (cap at max_score). Likely a data-entry error.

**Issue:** `P0010` difficulty = 'Very Hard'.  
**Action:** Ask for manual verification — reclassify to 'Hard' unless a new difficulty tier is being introduced (in which case the schema should be updated).

**Issue:** `SUB000208` status = 'OK'.  
**Action:** Correct to 'Accepted' — 'OK' is a non-standard alias for a successful submission.

**Issue:** `test_results` — `result_status = 'Correct'` used instead of 'Passed'.  
**Action:** Correct all 'Correct' → 'Passed' via bulk UPDATE on staging copy.

**Issue:** All `attendance_status` values are lowercase; 1 row has 'joined'.  
**Action:** Correct via UPPER/INITCAP mapping on staging (present→Present, absent→Absent, late→Late). For 'joined', ask for manual verification — may map to 'Late' or 'Present'.

**Issue:** Contest statuses are non-standard (published/done/scheduled).  
**Action:** Correct value mapping: published→Upcoming, scheduled→Upcoming, done→Completed, completed→Completed.

**Issue:** Operation request statuses are lowercase.  
**Action:** Correct via bulk UPDATE: pending→Pending, approved→Approved, rejected→Rejected.

---

### 5. Temporal Violations

**Issue:** `CT005` — end_time (11:00) is before start_time (12:00).  
**Action:** Ask for manual verification — likely a data entry swap; admin should confirm correct times.

**Issue:** `RG0019` — resolved_at (2025-03-29) is before requested_at (2025-03-30).  
**Action:** Correct by nullifying resolved_at — the resolution cannot precede the request; request re-submission of correct date.

**Issue:** `OP0011` — executed_at before requested_at.  
**Action:** Ask for manual verification — correct executed_at from operation logs.

---

### 6. NULL / Blank Mandatory Values

**Issue:** `S0005` has a blank email.  
**Action:** Ask for manual verification — email cannot be auto-corrected; must be supplied by the student or admin.

---

## Specific Dataset Examples (Minimum 8)

| # | ID | Table | Issue | Action |
|---|----|-------|-------|--------|
| 1 | SUB000056 | submissions | score = -10 | UPDATE to 0 |
| 2 | SUB000103 | submissions | score = 999 > max 75 | UPDATE to 75 |
| 3 | S0059 | students | batch_id = B999 (ghost) | Move to staging |
| 4 | E00718 | enrollments | student_id = S9999 (ghost) | Move to staging |
| 5 | P0010 | problems | difficulty = 'Very Hard' | Manual verify → 'Hard' |
| 6 | CT005 | contests | end_time < start_time | Manual verify |
| 7 | RG0019 | regrade_requests | resolved_at < requested_at | Nullify resolved_at |
| 8 | SUB000208 | submissions | status = 'OK' | UPDATE to 'Accepted' |
| 9 | A000032 | attendance | session_id = SES9999 | Delete |
| 10 | (CT001, P0066) | contest_problems | Duplicate composite key | Delete duplicate row |
