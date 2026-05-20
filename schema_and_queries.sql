-- ============================================================
-- Student Performance Analytics — MySQL Schema & Queries
-- Author: Narayana Vasan S S
-- ============================================================

-- 1. DATABASE & TABLES
-- ============================================================
CREATE DATABASE IF NOT EXISTS student_db;
USE student_db;

CREATE TABLE students (
    student_id   INT PRIMARY KEY AUTO_INCREMENT,
    name         VARCHAR(100) NOT NULL,
    roll_number  VARCHAR(20) UNIQUE NOT NULL,
    department   VARCHAR(50) NOT NULL,
    year         INT NOT NULL CHECK (year BETWEEN 1 AND 4),
    email        VARCHAR(100) UNIQUE,
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE subjects (
    subject_id   INT PRIMARY KEY AUTO_INCREMENT,
    subject_code VARCHAR(20) UNIQUE NOT NULL,
    subject_name VARCHAR(100) NOT NULL,
    department   VARCHAR(50) NOT NULL,
    credits      INT DEFAULT 3,
    semester     INT NOT NULL
);

CREATE TABLE marks (
    mark_id      INT PRIMARY KEY AUTO_INCREMENT,
    student_id   INT NOT NULL,
    subject_id   INT NOT NULL,
    internal     DECIMAL(5,2) DEFAULT 0,
    external     DECIMAL(5,2) DEFAULT 0,
    total        DECIMAL(5,2) GENERATED ALWAYS AS (internal + external) STORED,
    attendance   DECIMAL(5,2) DEFAULT 0,
    exam_year    YEAR NOT NULL,
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE,
    INDEX idx_status (student_id),
    INDEX idx_subject (subject_id)
);

-- ============================================================
-- 2. SEED DATA
-- ============================================================
INSERT INTO students (name, roll_number, department, year, email) VALUES
('Aarav Sharma',    'CS21001', 'CSE', 3, 'aarav@college.edu'),
('Priya Nair',      'CS21002', 'CSE', 3, 'priya@college.edu'),
('Rahul Verma',     'CS21003', 'CSE', 3, 'rahul@college.edu'),
('Sneha Iyer',      'CS21004', 'CSE', 3, 'sneha@college.edu'),
('Arjun Pillai',    'CS21005', 'CSE', 3, 'arjun@college.edu'),
('Divya Menon',     'CS21006', 'CSE', 3, 'divya@college.edu'),
('Karthik Rajan',   'CS21007', 'CSE', 3, 'karthik@college.edu'),
('Ananya Krishnan', 'CS21008', 'CSE', 3, 'ananya@college.edu');

INSERT INTO subjects (subject_code, subject_name, department, credits, semester) VALUES
('CS301', 'Data Structures',        'CSE', 4, 5),
('CS302', 'Database Systems',       'CSE', 4, 5),
('CS303', 'Operating Systems',      'CSE', 3, 5),
('CS304', 'Computer Networks',      'CSE', 3, 6),
('CS305', 'Machine Learning',       'CSE', 4, 6);

INSERT INTO marks (student_id, subject_id, internal, external, attendance, exam_year) VALUES
(1, 1, 28, 58, 92.5, 2024), (1, 2, 25, 52, 88.0, 2024), (1, 3, 22, 48, 85.0, 2024),
(2, 1, 30, 62, 95.0, 2024), (2, 2, 29, 60, 93.0, 2024), (2, 3, 27, 55, 91.0, 2024),
(3, 1, 18, 35, 72.0, 2024), (3, 2, 20, 38, 75.0, 2024), (3, 3, 15, 30, 68.0, 2024),
(4, 1, 26, 54, 89.0, 2024), (4, 2, 24, 50, 87.0, 2024), (4, 3, 23, 47, 84.0, 2024),
(5, 1, 30, 65, 97.0, 2024), (5, 2, 28, 60, 94.0, 2024), (5, 3, 29, 63, 96.0, 2024);

-- ============================================================
-- 3. ANALYTICAL QUERIES
-- ============================================================

-- Q1: Average score per subject with pass rate
SELECT
    sub.subject_name,
    COUNT(m.mark_id)                                      AS total_students,
    ROUND(AVG(m.total), 2)                                AS avg_score,
    ROUND(SUM(CASE WHEN m.total >= 40 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS pass_rate_pct
FROM marks m
JOIN subjects sub ON m.subject_id = sub.subject_id
GROUP BY sub.subject_id, sub.subject_name
ORDER BY avg_score DESC;

-- Q2: Top 3 students by overall average
SELECT
    s.name,
    s.roll_number,
    ROUND(AVG(m.total), 2) AS overall_avg,
    ROUND(AVG(m.attendance), 1) AS avg_attendance
FROM marks m
JOIN students s ON m.student_id = s.student_id
GROUP BY s.student_id, s.name, s.roll_number
ORDER BY overall_avg DESC
LIMIT 3;

-- Q3: Grade distribution using CASE WHEN
SELECT
    s.name,
    ROUND(AVG(m.total), 2) AS avg_score,
    CASE
        WHEN AVG(m.total) >= 75 THEN 'A+'
        WHEN AVG(m.total) >= 65 THEN 'A'
        WHEN AVG(m.total) >= 55 THEN 'B'
        WHEN AVG(m.total) >= 45 THEN 'C'
        WHEN AVG(m.total) >= 40 THEN 'D'
        ELSE 'F'
    END AS grade
FROM marks m
JOIN students s ON m.student_id = s.student_id
GROUP BY s.student_id, s.name
ORDER BY avg_score DESC;

-- Q4: Students with low attendance (HAVING clause)
SELECT
    s.name, s.roll_number,
    ROUND(AVG(m.attendance), 1) AS avg_attendance
FROM marks m
JOIN students s ON m.student_id = s.student_id
GROUP BY s.student_id, s.name, s.roll_number
HAVING avg_attendance < 75
ORDER BY avg_attendance ASC;
