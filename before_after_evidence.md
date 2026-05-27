# Before/After Evidence — Staging Repairs

## Repair 1: Negative Score (SUB000056)

**Before:**
| submission_id | score |
|--------------|-------|
| SUB000056 | -10 |

**Action:** `UPDATE stg_submissions SET score = '0' WHERE submission_id = 'SUB000056'`

**After:**
| submission_id | score |
|--------------|-------|
| SUB000056 | 0 |

---

## Repair 2: Score Exceeds Max (SUB000103)

**Before:**
| submission_id | score | max_score |
|--------------|-------|-----------|
| SUB000103 | 999 | 75 |

**Action:** `UPDATE stg_submissions SET score = max_score WHERE submission_id = 'SUB000103'`

**After:**
| submission_id | score | max_score |
|--------------|-------|-----------|
| SUB000103 | 75 | 75 |

---

## Repair 3: Invalid Submission Status (SUB000208)

**Before:**
| submission_id | status |
|--------------|--------|
| SUB000208 | OK |

**Action:** `UPDATE stg_submissions SET status = 'Accepted' WHERE submission_id = 'SUB000208' AND status = 'OK'`

**After:**
| submission_id | status |
|--------------|--------|
| SUB000208 | Accepted |

---

## Repair 4: Non-Standard test_result Status ('Correct')

**Before:**
| result_status | count |
|--------------|-------|
| Correct | (multiple rows) |

**Action:** `UPDATE stg_test_results SET result_status = 'Passed' WHERE result_status = 'Correct'`

**After:**
| result_status = 'Correct' count |
|---------------------------------|
| 0 |

---

## Repair 5: Duplicate contest_problem (CT001, P0066)

**Before:**
| rowid | contest_id | problem_id | problem_order |
|-------|-----------|-----------|--------------|
| X | CT001 | P0066 | 6 |
| Y | CT001 | P0066 | 6 |

**Action:** `DELETE FROM stg_contest_problems WHERE contest_id = 'CT001' AND problem_id = 'P0066' AND rowid NOT IN (SELECT MIN(rowid) ...)`

**After:**
| contest_id | problem_id | count |
|-----------|-----------|-------|
| CT001 | P0066 | 1 |

---

## Repair 6: Ghost Student Attendance (student_id = S9999)

**Before:**
6 attendance rows: A000018, A000068, A000104, A000176, A000227, A000257 — all with student_id = S9999

**Action:** Inserted all 6 into `rejected_records`, then deleted from `stg_attendance`

**After:**
| student_id = S9999 count |
|--------------------------|
| 0 |

---

## Repair 7: Ghost FK Enrollments (S9999 / C999)

**Before:**
| enrollment_id | student_id | course_id |
|--------------|-----------|----------|
| E00718 | S9999 | C001 |
| E00719 | S0100 | C999 |

**Action:** Moved both to `rejected_records`, deleted from `stg_enrollments`

**After:**
| Orphan enrollment count |
|------------------------|
| 0 |

---

## Repair 8: Temporal Violation in Regrade (RG0019)

**Before:**
| request_id | requested_at | resolved_at |
|-----------|-------------|------------|
| RG0019 | 2025-03-30 16:08:00 | 2025-03-29 16:08:00 |

**Action:** `UPDATE stg_regrade_requests SET resolved_at = NULL WHERE request_id = 'RG0019' AND resolved_at < requested_at`

**After:**
| request_id | requested_at | resolved_at |
|-----------|-------------|------------|
| RG0019 | 2025-03-30 16:08:00 | NULL |
