-- ====================================================================
-- DAY 21 OF SQL: BOYCE-CODD NORMAL FORM (BCNF / 3.5NF)
-- Topic: Eliminating Anomalies from Overlapping Candidate Keys
-- ====================================================================

-- --------------------------------------------------------------------
-- SETUP: DATABASE
-- --------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS day21_db;
USE day21_db;

DROP TABLE IF EXISTS student_advising_3nf;
DROP TABLE IF EXISTS student_advisors_bcnf;
DROP TABLE IF EXISTS advisors_bcnf;

-- ====================================================================
-- STEP 1: TABLE IN 3NF THAT VIOLATES BCNF (THE PROBLEM)
-- ====================================================================
-- Context: Each student has an advisor for a subject.
-- Business Rules:
--   1. An advisor advises only ONE subject.
--   2. A student can have multiple advisors, but only ONE advisor per subject.
-- Candidate Keys: (student_id, subject) OR (student_id, advisor_name)
-- Prime Attributes: student_id, subject, advisor_name (ALL attributes are prime!)
-- Functional Dependencies:
--   (student_id, subject) -> advisor_name (LHS is candidate key - valid in 3NF & BCNF)
--   advisor_name -> subject (LHS is NOT a candidate key!)
-- In 3NF: ALLOWED because 'subject' is a prime attribute!
-- In BCNF: VIOLATION because 'advisor_name' is NOT a Super Key!
CREATE TABLE student_advising_3nf (
    student_id INT,
    subject VARCHAR(50),
    advisor_name VARCHAR(50),
    PRIMARY KEY (student_id, subject)
);

INSERT INTO student_advising_3nf VALUES
(101, 'Data Science', 'Dr. Sharma'),
(102, 'Data Science', 'Dr. Sharma'), -- Duplication: Dr. Sharma -> Data Science
(101, 'Cloud DevOps', 'Prof. Rao'),
(103, 'Cloud DevOps', 'Prof. Rao');   -- Duplication: Prof. Rao -> Cloud DevOps

SELECT * FROM student_advising_3nf;
-- Problem: If student 103 drops out, we don't know who advises Cloud DevOps!


-- ====================================================================
-- STEP 2: DECOMPOSITION INTO BOYCE-CODD NORMAL FORM (BCNF)
-- Solution: Decompose so that every determinant is a Super Key!
-- ====================================================================

-- Table 1: Advisor-Subject Entity (advisor_id is the Primary/Super Key)
-- Dependency: advisor_id -> advisor_name, subject (LHS is a Super Key - BCNF Satisfied!)
CREATE TABLE advisors_bcnf (
    advisor_id INT PRIMARY KEY,
    advisor_name VARCHAR(50) NOT NULL UNIQUE,
    subject VARCHAR(50) NOT NULL
);

-- Table 2: Student-Advisor Assignment Bridge
-- Dependency: (student_id, advisor_id) is the Composite Primary/Super Key
CREATE TABLE student_advisors_bcnf (
    student_id INT,
    advisor_id INT,
    PRIMARY KEY (student_id, advisor_id),
    FOREIGN KEY (advisor_id) REFERENCES advisors_bcnf(advisor_id)
);


-- ====================================================================
-- STEP 3: INSERT CLEAN NORMALIZED DATA (BCNF COMPLIANT)
-- ====================================================================
INSERT INTO advisors_bcnf (advisor_id, advisor_name, subject) VALUES
(1, 'Dr. Sharma', 'Data Science'),
(2, 'Prof. Rao',   'Cloud DevOps'),
(3, 'Dr. Patel',  'Artificial Intelligence'); -- Can add new advisor without any students!

INSERT INTO student_advisors_bcnf (student_id, advisor_id) VALUES
(101, 1), -- Harish advised by Dr. Sharma (Data Science)
(102, 1), -- Rahul advised by Dr. Sharma (Data Science)
(101, 2), -- Harish advised by Prof. Rao (Cloud DevOps)
(103, 2); -- Priya advised by Prof. Rao (Cloud DevOps)


-- ====================================================================
-- STEP 4: REASSEMBLING DATA WITH AN INNER JOIN QUERY
-- Full data reconstruction with zero redundancy and strict BCNF!
-- ====================================================================
SELECT 
    sa.student_id,
    a.advisor_name,
    a.subject
FROM student_advisors_bcnf sa
INNER JOIN advisors_bcnf a ON sa.advisor_id = a.advisor_id
ORDER BY sa.student_id ASC, a.subject ASC;
