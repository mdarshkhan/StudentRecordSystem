-- StudentRecordSystem - Views for GPA, course averages, analytics
USE student_record_system;

-- View: student semester GPA
DROP VIEW IF EXISTS v_student_semester_gpa;
CREATE VIEW v_student_semester_gpa AS
SELECT
  s.id AS student_id,
  CONCAT(s.first_name, ' ', s.last_name) AS student_name,
  e.semester,
  e.year,
  ROUND(SUM(
    CASE
      WHEN IFNULL(ROUND(100 * SUM(m.score / m.max_score * m.weight),2),0) >= 90 THEN 4.0
      WHEN IFNULL(ROUND(100 * SUM(m.score / m.max_score * m.weight),2),0) >= 80 THEN 3.0
      WHEN IFNULL(ROUND(100 * SUM(m.score / m.max_score * m.weight),2),0) >= 70 THEN 2.0
      WHEN IFNULL(ROUND(100 * SUM(m.score / m.max_score * m.weight),2),0) >= 60 THEN 1.0
      ELSE 0.0
    END * c.credits)
  ) / NULLIF(SUM(c.credits),0), 3) AS gpa
FROM enrollments e
JOIN students s ON s.id = e.student_id
JOIN courses c ON c.id = e.course_id
LEFT JOIN marks m ON m.enrollment_id = e.id
GROUP BY s.id, e.semester, e.year;

-- View: course averages (percent and grade point) by semester/year
DROP VIEW IF EXISTS v_course_averages;
CREATE VIEW v_course_averages AS
SELECT
  c.id AS course_id,
  c.code AS course_code,
  c.title AS course_title,
  e.semester,
  e.year,
  ROUND(AVG(IFNULL(100 * SUM(m.score / m.max_score * m.weight),0)),2) AS avg_percent,
  ROUND(AVG(
    CASE
      WHEN IFNULL(ROUND(100 * SUM(m.score / m.max_score * m.weight),2),0) >= 90 THEN 4.0
      WHEN IFNULL(ROUND(100 * SUM(m.score / m.max_score * m.weight),2),0) >= 80 THEN 3.0
      WHEN IFNULL(ROUND(100 * SUM(m.score / m.max_score * m.weight),2),0) >= 70 THEN 2.0
      WHEN IFNULL(ROUND(100 * SUM(m.score / m.max_score * m.weight),2),0) >= 60 THEN 1.0
      ELSE 0.0
    END), 3) AS avg_grade_point
FROM enrollments e
JOIN courses c ON c.id = e.course_id
LEFT JOIN marks m ON m.enrollment_id = e.id
GROUP BY c.id, e.semester, e.year;

-- View: high-level analytics per semester/year
DROP VIEW IF EXISTS v_performance_analytics;
CREATE VIEW v_performance_analytics AS
SELECT
  e.semester,
  e.year,
  COUNT(DISTINCT e.student_id) AS students_enrolled,
  COUNT(DISTINCT e.course_id) AS courses_offered,
  ROUND(AVG(t.gpa),3) AS avg_gpa
FROM enrollments e
LEFT JOIN (
  SELECT student_id, semester, year, ROUND(SUM(course_gp * credits) / NULLIF(SUM(credits),0), 3) AS gpa
  FROM (
    SELECT e.student_id, e.semester, e.year, c.credits,
      CASE
        WHEN IFNULL(ROUND(100 * SUM(m.score / m.max_score * m.weight),2),0) >= 90 THEN 4.0
        WHEN IFNULL(ROUND(100 * SUM(m.score / m.max_score * m.weight),2),0) >= 80 THEN 3.0
        WHEN IFNULL(ROUND(100 * SUM(m.score / m.max_score * m.weight),2),0) >= 70 THEN 2.0
        WHEN IFNULL(ROUND(100 * SUM(m.score / m.max_score * m.weight),2),0) >= 60 THEN 1.0
        ELSE 0.0
      END AS course_gp
    FROM enrollments e
    JOIN courses c ON c.id = e.course_id
    LEFT JOIN marks m ON m.enrollment_id = e.id
    GROUP BY e.id, c.credits
  ) t
  GROUP BY student_id, semester, year
) t ON t.semester = e.semester AND t.year = e.year
GROUP BY e.semester, e.year;

-- End of views
