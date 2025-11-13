-- StudentRecordSystem - Stored Procedures (MySQL 8)
USE student_record_system;

DELIMITER $$

-- sp_add_student: insert a new student and return the new id
CREATE PROCEDURE sp_add_student(
  IN p_first_name VARCHAR(60),
  IN p_last_name VARCHAR(60),
  IN p_dob DATE,
  IN p_gender ENUM('M','F','O'),
  IN p_email VARCHAR(255),
  IN p_phone VARCHAR(30),
  IN p_address TEXT
)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    -- Rollback on any error
    ROLLBACK;
    SELECT NULL AS student_id, 'ERROR' AS status;
  END;

  START TRANSACTION;
    INSERT INTO students (first_name, last_name, date_of_birth, gender, email, phone, address)
    VALUES (p_first_name, p_last_name, p_dob, p_gender, p_email, p_phone, p_address);
    SELECT LAST_INSERT_ID() AS student_id, 'OK' AS status;
  COMMIT;
END$$

-- sp_record_marks: add a mark row for an enrollment with basic validation
CREATE PROCEDURE sp_record_marks(
  IN p_enrollment_id BIGINT,
  IN p_assessment_type ENUM('assignment','quiz','midterm','final','project'),
  IN p_score DECIMAL(5,2),
  IN p_max_score DECIMAL(5,2),
  IN p_weight DECIMAL(4,3)
)
BEGIN
  DECLARE v_exists INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    SELECT 'ERROR' AS status;
  END;

  START TRANSACTION;
    SELECT COUNT(1) INTO v_exists FROM enrollments WHERE id = p_enrollment_id;
    IF v_exists = 0 THEN
      ROLLBACK;
      SELECT 'ENROLLMENT_NOT_FOUND' AS status;
    ELSE
      INSERT INTO marks (enrollment_id, assessment_type, score, max_score, weight)
      VALUES (p_enrollment_id, p_assessment_type, p_score, p_max_score, p_weight);
      COMMIT;
      SELECT 'OK' AS status, LAST_INSERT_ID() AS mark_id;
    END IF;
END$$

-- sp_get_student_report: detailed report for a student in a semester/year and compute GPA
CREATE PROCEDURE sp_get_student_report(
  IN p_student_id INT,
  IN p_semester ENUM('Spring','Summer','Fall','Winter'),
  IN p_year YEAR
)
BEGIN
  -- Returns: per-course breakdown and overall GPA
  -- Use a derived table to compute weighted percent per enrollment

  -- Per-course breakdown
  SELECT
    c.code,
    c.title,
    c.credits,
    e.id AS enrollment_id,
    IFNULL(ROUND(100 * SUM(m.score / m.max_score * m.weight), 2), 0) AS percent_score,
    CASE
      WHEN IFNULL(ROUND(100 * SUM(m.score / m.max_score * m.weight),2),0) >= 90 THEN 4.0
      WHEN IFNULL(ROUND(100 * SUM(m.score / m.max_score * m.weight),2),0) >= 80 THEN 3.0
      WHEN IFNULL(ROUND(100 * SUM(m.score / m.max_score * m.weight),2),0) >= 70 THEN 2.0
      WHEN IFNULL(ROUND(100 * SUM(m.score / m.max_score * m.weight),2),0) >= 60 THEN 1.0
      ELSE 0.0
    END AS grade_point
  FROM enrollments e
  JOIN courses c ON c.id = e.course_id
  LEFT JOIN marks m ON m.enrollment_id = e.id
  WHERE e.student_id = p_student_id AND e.semester = p_semester AND e.year = p_year
  GROUP BY e.id, c.id, c.code, c.title, c.credits
  ORDER BY c.code;

  -- Overall GPA (weighted by course credits)
  SELECT
    ROUND(SUM(course_gp * credits) / NULLIF(SUM(credits),0), 3) AS gpa
  FROM (
    SELECT c.credits,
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
    WHERE e.student_id = p_student_id AND e.semester = p_semester AND e.year = p_year
    GROUP BY e.id, c.credits
  ) t;

END$$

-- sp_get_top_performers: compute GPA per student for a semester/year and return top N
CREATE PROCEDURE sp_get_top_performers(
  IN p_semester ENUM('Spring','Summer','Fall','Winter'),
  IN p_year YEAR,
  IN p_limit INT
)
BEGIN
  -- Compute GPA per student similar to sp_get_student_report but across students
  SELECT
    s.id AS student_id,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    ROUND(SUM(course_gp * credits) / NULLIF(SUM(credits),0), 3) AS gpa
  FROM (
    SELECT e.student_id, c.credits,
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
    WHERE e.semester = p_semester AND e.year = p_year
    GROUP BY e.id, c.credits
  ) per_course
  JOIN students s ON s.id = per_course.student_id
  GROUP BY s.id, s.first_name, s.last_name
  HAVING SUM(credits) > 0
  ORDER BY gpa DESC
  LIMIT p_limit;

END$$

DELIMITER ;

-- End of procedures
