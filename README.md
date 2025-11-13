# StudentRecordSystem (SQL-only)

This folder contains a complete SQL-only project for a Student Record System targeted at MySQL 8.

Files:
- `schema.sql` — schema creation (database, tables, indexes, constraints)
- `seed_data.sql` — seed data: 50 students, 8 courses, teachers, enrollments and marks
- `procs.sql` — stored procedures: `sp_add_student`, `sp_record_marks`, `sp_get_student_report`, `sp_get_top_performers`
- `views.sql` — useful views for GPA, course averages and analytics

How to run (MySQL CLI)

1. Open a terminal/PowerShell and run the schema to create the database and tables.

```powershell
mysql -u root -p < "c:\Users\Aarash\OneDrive\Desktop\MY github projects\StudentRecordSystem\schema.sql"
```

2. Load seed data (teachers, courses, students, enrollments, marks).

```powershell
mysql -u root -p < "c:\Users\Aarash\OneDrive\Desktop\MY github projects\StudentRecordSystem\seed_data.sql"
```

3. Create stored procedures.

```powershell
mysql -u root -p < "c:\Users\Aarash\OneDrive\Desktop\MY github projects\StudentRecordSystem\procs.sql"
```

4. Create views.

```powershell
mysql -u root -p < "c:\Users\Aarash\OneDrive\Desktop\MY github projects\StudentRecordSystem\views.sql"
```

Alternative: MySQL Workbench

- Open each SQL file in Workbench and execute in order: `schema.sql`, `seed_data.sql`, `procs.sql`, `views.sql`.

Sample usage (queries)

1) Add a student using the stored procedure and get the new id:

```sql
CALL sp_add_student('Test','Student','2002-02-02','O','test.student@example.edu','+1-555-9999','100 Example Rd');
-- returns: student_id and status
```

2) Record a new mark for an enrollment (use a valid enrollment id from `enrollments`):

```sql
CALL sp_record_marks(1, 'assignment', 85.5, 100.00, 0.30);
-- returns status and inserted mark id
```

3) Student report (per-course breakdown + GPA):

```sql
-- Replace 1 with desired student id, semester 'Fall', year 2025
CALL sp_get_student_report(1, 'Fall', 2025);

-- Expected output: two result sets
-- 1) list of courses with percent_score and grade_point
-- 2) a single-row result with overall gpa
```

4) Top performers for a semester:

```sql
CALL sp_get_top_performers('Fall', 2025, 10);

-- Expected output: student_id, student_name, gpa ordered by gpa desc limited to 10
```

Sample output excerpts

1) Per-course breakdown (example)

| code | title                        | credits | enrollment_id | percent_score | grade_point |
|------|------------------------------|---------|---------------|---------------|-------------|
| CS101| Introduction to Computer Sci | 3.0     | 1             | 78.45         | 2.0         |
| MATH201 | Calculus I                | 4.0     | 2             | 85.12         | 3.0         |

2) Overall GPA (example)

| gpa  |
|------|
| 2.857 |

Notes & assumptions

- The schema uses `InnoDB` and `utf8mb4` and includes realistic constraints and indexes.
- The grade point mapping is a simple example: 90+ = 4.0, 80-89 = 3.0, 70-79 = 2.0, 60-69 = 1.0, <60 = 0.0.
- `seed_data.sql` inserts marks using `RAND()` to simulate variability; results will differ on each run.
- Procedures include basic transaction/error handling with `ROLLBACK` on exception.

Next steps / improvements

- Add role/account and privileges for an application user (avoid using root in production).
- Add more robust grading scales, retake logic, and exam re-weighting.
- Add unit tests or a small script that queries the database and validates expected counts and GPA ranges.

Questions or requests? Tell me how you'd like the grading scale adjusted or if you want CSV loaders for bulk imports.
