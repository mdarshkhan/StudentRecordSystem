-- StudentRecordSystem - Seed data
USE student_record_system;

-- Teachers (8)
INSERT INTO teachers (first_name, last_name, email, phone, hire_date)
VALUES
('Emily','Johnson','emily.johnson@university.edu','+1-555-0100','2015-08-01'),
('Daniel','Martinez','daniel.martinez@university.edu','+1-555-0101','2012-06-15'),
('Olivia','Brown','olivia.brown@university.edu','+1-555-0102','2018-01-10'),
('Michael','Garcia','michael.garcia@university.edu','+1-555-0103','2010-09-30'),
('Sophia','Davis','sophia.davis@university.edu','+1-555-0104','2016-03-20'),
('Matthew','Wilson','matthew.wilson@university.edu','+1-555-0105','2014-11-11'),
('Ava','Anderson','ava.anderson@university.edu','+1-555-0106','2019-07-01'),
('Christopher','Thomas','christopher.thomas@university.edu','+1-555-0107','2009-02-22');

-- Courses (8) assigned to teachers
INSERT INTO courses (code, title, credits, teacher_id)
VALUES
('CS101','Introduction to Computer Science',3.0,1),
('CS102','Data Structures and Algorithms',4.0,2),
('MATH201','Calculus I',4.0,3),
('MATH202','Linear Algebra',3.0,4),
('ENG101','Academic Writing',3.0,5),
('PHY101','Physics I',4.0,6),
('HIST110','World History',3.0,7),
('STAT250','Introduction to Statistics',3.0,8);

-- Students (50) -- realistic names & emails
INSERT INTO students (first_name, last_name, date_of_birth, gender, email, phone, address)
VALUES
('Liam','Smith','2002-03-12','M','liam.smith50@example.edu','+1-555-1001','123 Maple St'),
('Emma','Johnson','2001-07-24','F','emma.johnson51@example.edu','+1-555-1002','45 Oak Ave'),
('Noah','Williams','2003-11-05','M','noah.williams52@example.edu','+1-555-1003','78 Pine Rd'),
('Olivia','Jones','2002-01-30','F','olivia.jones53@example.edu','+1-555-1004','9 Cedar Ln'),
('William','Brown','2000-05-16','M','william.brown54@example.edu','+1-555-1005','101 Birch Blvd'),
('Ava','Davis','2001-12-03','F','ava.davis55@example.edu','+1-555-1006','20 Spruce St'),
('James','Miller','2002-08-09','M','james.miller56@example.edu','+1-555-1007','300 Aspen Way'),
('Isabella','Wilson','2003-04-22','F','isabella.wilson57@example.edu','+1-555-1008','14 Walnut St'),
('Benjamin','Moore','2001-02-18','M','benjamin.moore58@example.edu','+1-555-1009','7 Cherry Cir'),
('Sophia','Taylor','2002-09-27','F','sophia.taylor59@example.edu','+1-555-1010','88 Poplar Dr'),
('Elijah','Anderson','2000-10-11','M','elijah.anderson60@example.edu','+1-555-1011','16 Magnolia Pl'),
('Mia','Thomas','2003-06-02','F','mia.thomas61@example.edu','+1-555-1012','44 Willow Ln'),
('Lucas','Jackson','2001-03-03','M','lucas.jackson62@example.edu','+1-555-1013','55 Palm St'),
('Charlotte','White','2002-11-20','F','charlotte.white63@example.edu','+1-555-1014','23 Redwood Rd'),
('Mason','Harris','2000-07-07','M','mason.harris64@example.edu','+1-555-1015','67 Sycamore Ave'),
('Amelia','Martin','2003-05-14','F','amelia.martin65@example.edu','+1-555-1016','2 Dogwood St'),
('Logan','Thompson','2001-09-09','M','logan.thompson66@example.edu','+1-555-1017','99 Cypress Ct'),
('Harper','Garcia','2002-02-25','F','harper.garcia67@example.edu','+1-555-1018','31 Olive Dr'),
('Alexander','Martinez','2000-12-13','M','alexander.martinez68@example.edu','+1-555-1019','72 Hickory Ln'),
('Evelyn','Robinson','2003-08-30','F','evelyn.robinson69@example.edu','+1-555-1020','5 Linden St'),
('Ethan','Clark','2002-04-18','M','ethan.clark70@example.edu','+1-555-1021','200 Juniper Rd'),
('Abigail','Rodriguez','2001-06-21','F','abigail.rodriguez71@example.edu','+1-555-1022','11 Alder Way'),
('Henry','Lewis','2000-01-01','M','henry.lewis72@example.edu','+1-555-1023','38 Beech St'),
('Emily','Lee','2003-10-29','F','emily.lee73@example.edu','+1-555-1024','6 Palm Ct'),
('Owen','Walker','2002-05-05','M','owen.walker74@example.edu','+1-555-1025','81 Maple Row'),
('Ella','Hall','2001-11-11','F','ella.hall75@example.edu','+1-555-1026','17 Pine View'),
('Wyatt','Allen','2003-01-19','M','wyatt.allen76@example.edu','+1-555-1027','90 Ridge St'),
('Avery','Young','2002-03-08','F','avery.young77@example.edu','+1-555-1028','24 Grove Ave'),
('Sebastian','Hernandez','2000-09-14','M','sebastian.hernandez78@example.edu','+1-555-1029','47 Lake Dr'),
('Sofia','King','2001-02-02','F','sofia.king79@example.edu','+1-555-1030','3 Meadow Ln'),
('Carter','Wright','2002-06-06','M','carter.wright80@example.edu','+1-555-1031','150 Hilltop Rd'),
('Scarlett','Lopez','2003-12-12','F','scarlett.lopez81@example.edu','+1-555-1032','25 Valley St'),
('Julian','Hill','2001-08-08','M','julian.hill82@example.edu','+1-555-1033','14 Harbor Ave'),
('Victoria','Scott','2000-04-04','F','victoria.scott83@example.edu','+1-555-1034','66 Harbor Ln'),
('Luca','Green','2002-10-10','M','luca.green84@example.edu','+1-555-1035','8 Orchard St'),
('Grace','Adams','2003-07-07','F','grace.adams85@example.edu','+1-555-1036','93 Meadowbrook'),
('Levi','Baker','2001-01-15','M','levi.baker86@example.edu','+1-555-1037','29 Harbor Rd'),
('Hannah','Nelson','2002-02-28','F','hannah.nelson87@example.edu','+1-555-1038','60 Oak Ridge'),
('Isaac','Carter','2000-05-23','M','isaac.carter88@example.edu','+1-555-1039','7 Canyon Blvd'),
('Zoe','Mitchell','2003-03-03','F','zoe.mitchell89@example.edu','+1-555-1040','404 Park Ave'),
('Gabriel','Perez','2001-09-19','M','gabriel.perez90@example.edu','+1-555-1041','121 River Rd'),
('Nora','Roberts','2002-12-02','F','nora.roberts91@example.edu','+1-555-1042','18 Sunset St'),
('Joshua','Turner','2000-11-11','M','joshua.turner92@example.edu','+1-555-1043','33 Forest Dr'),
('Lily','Phillips','2003-06-06','F','lily.phillips93@example.edu','+1-555-1044','404 Elm St'),
('Caleb','Campbell','2001-04-04','M','caleb.campbell94@example.edu','+1-555-1045','55 Beacon Rd'),
('Aria','Parker','2002-07-07','F','aria.parker95@example.edu','+1-555-1046','77 Summit Ave');

-- Enroll students into a deterministic set of courses for Fall 2025
-- Each student will be enrolled in 3 courses using modular distribution
INSERT INTO enrollments (student_id, course_id, semester, year, status)
SELECT s.id, ((s.id + 0 - 1) % 8) + 1 AS course_id, 'Fall', 2025, 'enrolled'
FROM students s;

INSERT INTO enrollments (student_id, course_id, semester, year, status)
SELECT s.id, ((s.id + 1 - 1) % 8) + 1 AS course_id, 'Fall', 2025, 'enrolled'
FROM students s;

INSERT INTO enrollments (student_id, course_id, semester, year, status)
SELECT s.id, ((s.id + 2 - 1) % 8) + 1 AS course_id, 'Fall', 2025, 'enrolled'
FROM students s;

-- Marks: for each enrollment, create 3 assessments (assignment, midterm, final) with typical weights
INSERT INTO marks (enrollment_id, assessment_type, score, max_score, weight)
SELECT e.id, 'assignment', ROUND(60 + RAND() * 30, 2), 100.00, 0.30
FROM enrollments e;

INSERT INTO marks (enrollment_id, assessment_type, score, max_score, weight)
SELECT e.id, 'midterm', ROUND(50 + RAND() * 40, 2), 100.00, 0.30
FROM enrollments e;

INSERT INTO marks (enrollment_id, assessment_type, score, max_score, weight)
SELECT e.id, 'final', ROUND(50 + RAND() * 45, 2), 100.00, 0.40
FROM enrollments e;

-- Example: mark some enrollments as completed if final exists and average > 0 (simple update)
UPDATE enrollments e
JOIN (
  SELECT enrollment_id, SUM(score * weight / max_score) AS weighted_fraction
  FROM marks
  GROUP BY enrollment_id
) m ON e.id = m.enrollment_id
SET e.status = 'completed'
WHERE (m.weighted_fraction IS NOT NULL) AND (m.weighted_fraction >= 0);

-- End of seed data
