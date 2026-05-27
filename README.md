# Part 3 — Data Integrity Audit, Debugging & Repair Plan

## Dataset
CodeJudge SQL DBMS v2 — 16 tables, SQLite (codejudge_raw.db)

## Files

| File | Description |
|------|-------------|
| `import_validation.sql` | Task 1: Row count checks, distinct PK counts, NULL checks |
| `integrity_audit.sql` | Task 2 & 3: Duplicate PK/composite key checks + FK orphan checks |
| `domain_rule_checks.sql` | Task 4: Invalid values, temporal violations, NULL mandatory fields |
| `repair_plan.md` | Task 5: Repair strategy with 10 specific dataset examples |
| `staging_repair_scripts.sql` | Task 6: Staging copies + 8 safe repair scripts |
| `before_after_evidence.md` | Task 6: Before/after evidence for each repair |

## Key Findings Summary

- **Duplicate PK:** SUB000701 (submissions), CJ250120 roll number (students)
- **Duplicate composite keys:** enrollments, contest_problems, test_results, attendance
- **FK orphans:** Every table has at least one ghost ID (S9999, P9999, B999, etc.)
- **Domain violations:** Negative score, score > max, invalid difficulty, invalid statuses (case + value issues)
- **Temporal violations:** CT005 end < start; RG0019 resolved < requested; OP0011 executed < requested
- **Null/blank:** S0005 missing email
