# University Relational Database — Design & Query

A normalized relational database simulating a university information system. Covers schema design, table creation with constraints, sample data insertion, and SQL query execution.

---

## Project Structure

```
university_db.sql
├── Step 1 & 2 — Schema design + Table creation (DDL)
├── Step 3     — Sample data insertion (DML)
└── Step 4     — Query execution (DML / DQL)
```

---

## Entity Relationship Overview

```
Instructors ──< Courses >──< Enrollments >── Students
```

| Table | Description |
|---|---|
| `Instructors` | Stores instructor name and department |
| `Courses` | Stores course title, credits, and assigned instructor |
| `Students` | Stores student name, email, and age |
| `Enrollments` | Junction table linking students to courses, holds grade |

---

## Schema

### Instructors
| Column | Type | Constraints |
|---|---|---|
| `instructor_id` | INT | PRIMARY KEY |
| `name` | VARCHAR(100) | NOT NULL |
| `department` | VARCHAR(100) | NOT NULL |

### Courses
| Column | Type | Constraints |
|---|---|---|
| `course_id` | INT | PRIMARY KEY |
| `title` | VARCHAR(150) | NOT NULL, UNIQUE |
| `credits` | INT | NOT NULL, CHECK (1–6) |
| `instructor_id` | INT | NOT NULL, FK → Instructors |

### Students
| Column | Type | Constraints |
|---|---|---|
| `student_id` | INT | PRIMARY KEY |
| `name` | VARCHAR(100) | NOT NULL |
| `email` | VARCHAR(150) | NOT NULL, UNIQUE |
| `age` | INT | NOT NULL, CHECK (> 17) |

### Enrollments
| Column | Type | Constraints |
|---|---|---|
| `student_id` | INT | PK + FK → Students |
| `course_id` | INT | PK + FK → Courses |
| `grade` | CHAR(2) | CHECK (A, B, C, D, F, IP) |

---

## Normalization

The schema satisfies **Third Normal Form (3NF)**:

- **1NF** — All columns hold atomic values; no repeating groups.
- **2NF** — No partial dependencies. In `Enrollments`, `grade` depends on the full composite key `(student_id, course_id)`, not on either column alone.
- **3NF** — No transitive dependencies. `department` is stored on `Instructors`, not on `Courses`, eliminating the chain `course → instructor → department`.

---

## Sample Data

**Instructors**
| ID | Name | Department |
|---|---|---|
| 1 | Dr. Amara Osei | Computer Science |
| 2 | Prof. Linda Martins | Mathematics |
| 3 | Dr. Kevin Nwosu | Information Systems |

**Courses**
| ID | Title | Credits | Instructor |
|---|---|---|---|
| 101 | Database Systems | 3 | Dr. Amara Osei |
| 102 | Calculus I | 4 | Prof. Linda Martins |
| 103 | Systems Analysis | 3 | Dr. Kevin Nwosu |

**Students**
| ID | Name | Email | Age |
|---|---|---|---|
| 1001 | Fatima Al-Hassan | fatima@uni.edu | 21 |
| 1002 | James Okafor | james@uni.edu | 19 |
| 1003 | Priya Sharma | priya@uni.edu | 22 |
| 1004 | Carlos Mendes | carlos@uni.edu | 20 |

**Enrollments**
| Student | Course | Grade |
|---|---|---|
| Fatima Al-Hassan | Database Systems | A |
| James Okafor | Database Systems | B |
| Fatima Al-Hassan | Calculus I | IP |
| Priya Sharma | Systems Analysis | A |

> Carlos Mendes has no enrollments — used to demonstrate the unenrolled-student query.

---

## Queries

### Q1 — Students enrolled in "Database Systems"
```sql
SELECT s.student_id, s.name, s.email, e.grade
FROM Students s
JOIN Enrollments e ON s.student_id = e.student_id
JOIN Courses     c ON e.course_id  = c.course_id
WHERE c.title = 'Database Systems';
```

### Q2 — All courses with their instructors
```sql
SELECT c.course_id, c.title, c.credits, i.name AS instructor_name, i.department
FROM Courses c
JOIN Instructors i ON c.instructor_id = i.instructor_id;
```

### Q3 — Students not enrolled in any course
```sql
SELECT s.student_id, s.name, s.email
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id
WHERE e.student_id IS NULL;
```

### Q4 — Update a student's email
```sql
UPDATE Students
SET   email = 'james.okafor@uni.edu'
WHERE student_id = 1002;
```

### Q5 — Delete a course by ID
```sql
-- Remove dependent enrollments first (foreign key constraint)
DELETE FROM Enrollments WHERE course_id = 103;
DELETE FROM Courses     WHERE course_id = 103;
```

---

## How to Run

1. Open any SQL client (MySQL Workbench, pgAdmin, DB Browser for SQLite, etc.).
2. Create a new database: `CREATE DATABASE university_db;`
3. Select the database and run `university_db.sql` in full.

> The file is written in standard SQL and is compatible with MySQL, PostgreSQL, and SQLite with minimal or no changes.
