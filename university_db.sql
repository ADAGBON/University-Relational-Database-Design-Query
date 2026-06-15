-- ============================================================
-- UNIVERSITY RELATIONAL DATABASE
-- Steps: Schema Design → Table Creation → Sample Data → Queries
-- ============================================================


-- ============================================================
-- STEP 1 & 2: SCHEMA DESIGN + TABLE CREATION
-- Normalization: all tables are in 3NF
--   - No repeating groups (1NF)
--   - No partial dependencies (2NF — composite PKs handled in Enrollments)
--   - No transitive dependencies (3NF — department lives on Instructors, not Courses)
-- ============================================================

-- Assign a course to an instructor via a foreign key on Courses.
-- This avoids transitive dependency: course title → instructor → department.

CREATE TABLE Instructors (
    instructor_id   INT             PRIMARY KEY,
    name            VARCHAR(100)    NOT NULL,
    department      VARCHAR(100)    NOT NULL
);

CREATE TABLE Courses (
    course_id       INT             PRIMARY KEY,
    title           VARCHAR(150)    NOT NULL UNIQUE,
    credits         INT             NOT NULL CHECK (credits BETWEEN 1 AND 6),
    instructor_id   INT             NOT NULL,
    FOREIGN KEY (instructor_id) REFERENCES Instructors(instructor_id)
);

CREATE TABLE Students (
    student_id      INT             PRIMARY KEY,
    name            VARCHAR(100)    NOT NULL,
    email           VARCHAR(150)    NOT NULL UNIQUE,
    age             INT             NOT NULL CHECK (age > 17)
);

-- Enrollments is the junction table resolving the many-to-many
-- relationship between Students and Courses.
CREATE TABLE Enrollments (
    student_id      INT             NOT NULL,
    course_id       INT             NOT NULL,
    grade           CHAR(2)         CHECK (grade IN ('A', 'B', 'C', 'D', 'F', 'IP', NULL)),
    PRIMARY KEY (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (course_id)  REFERENCES Courses(course_id)
);


-- ============================================================
-- STEP 3: SAMPLE DATA
-- ============================================================

-- Instructors (3)
INSERT INTO Instructors (instructor_id, name, department) VALUES
    (1, 'Dr. Amara Osei',     'Computer Science'),
    (2, 'Prof. Linda Martins', 'Mathematics'),
    (3, 'Dr. Kevin Nwosu',    'Information Systems');

-- Courses (3) — each assigned to an instructor
INSERT INTO Courses (course_id, title, credits, instructor_id) VALUES
    (101, 'Database Systems',      3, 1),
    (102, 'Calculus I',            4, 2),
    (103, 'Systems Analysis',      3, 3);

-- Students (3)
INSERT INTO Students (student_id, name, email, age) VALUES
    (1001, 'Fatima Al-Hassan',  'fatima@uni.edu',  21),
    (1002, 'James Okafor',      'james@uni.edu',   19),
    (1003, 'Priya Sharma',      'priya@uni.edu',   22),
    (1004, 'Carlos Mendes',     'carlos@uni.edu',  20);  -- enrolled in nothing (used in Step 4)

-- Enrollments (4 records covering different students and courses)
INSERT INTO Enrollments (student_id, course_id, grade) VALUES
    (1001, 101, 'A'),   -- Fatima → Database Systems
    (1002, 101, 'B'),   -- James  → Database Systems
    (1001, 102, 'IP'),  -- Fatima → Calculus I (in progress)
    (1003, 103, 'A');   -- Priya  → Systems Analysis


-- ============================================================
-- STEP 4: QUERIES
-- ============================================================

-- Q1: Retrieve all students enrolled in "Database Systems"
SELECT
    s.student_id,
    s.name        AS student_name,
    s.email,
    e.grade
FROM Students s
JOIN Enrollments e ON s.student_id = e.student_id
JOIN Courses     c ON e.course_id  = c.course_id
WHERE c.title = 'Database Systems';


-- Q2: List all courses along with the names of their instructors
SELECT
    c.course_id,
    c.title         AS course_title,
    c.credits,
    i.name          AS instructor_name,
    i.department
FROM Courses c
JOIN Instructors i ON c.instructor_id = i.instructor_id;


-- Q3: Find students who are NOT enrolled in any course
SELECT
    s.student_id,
    s.name,
    s.email
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id
WHERE e.student_id IS NULL;


-- Q4: Update the email address of a student (James Okafor)
UPDATE Students
SET   email = 'james.okafor@uni.edu'
WHERE student_id = 1002;

-- Verify the update
SELECT student_id, name, email FROM Students WHERE student_id = 1002;


-- Q5: Delete a course by its ID (removes course 103 – Systems Analysis)
-- Must remove related enrollments first to satisfy the foreign key constraint
DELETE FROM Enrollments WHERE course_id = 103;
DELETE FROM Courses     WHERE course_id = 103;

-- Verify the deletion
SELECT * FROM Courses;
