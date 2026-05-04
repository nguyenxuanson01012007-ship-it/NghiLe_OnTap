CREATE DATABASE EDU_PRO;
USE EDU_PRO;

CREATE TABLE teachers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    salary DECIMAL(15, 2) NOT NULL CHECK (salary >= 0)
);

CREATE TABLE courses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    teacher_id INT,
    credits INT NOT NULL CHECK (credits > 0),
    tuition_fee DECIMAL(15, 2) NOT NULL,
    FOREIGN KEY (teacher_id) REFERENCES teachers(id) ON DELETE SET NULL
);

CREATE TABLE students (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    gender ENUM('Male', 'Female', 'Other')
);

CREATE TABLE enrollments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    enroll_date DATE DEFAULT (CURRENT_DATE),
    score DECIMAL(4, 2) DEFAULT NULL CHECK (score >= 0 AND score <= 10),
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);

INSERT INTO teachers (full_name, salary) VALUES 
('Nguyen Van A', 15000000),
('Tran Thi B', 18000000),
('Le Van C', 20000000);

INSERT INTO courses (course_name, teacher_id, credits, tuition_fee) VALUES 
('Lập trình IT cơ bản', 1, 3, 3000000),
('Cấu trúc dữ liệu IT', 1, 4, 4000000),
('Cơ sở dữ liệu', 2, 3, 3000000),
('Triết Học', 2, 3, 3000000),
('Tiếng Anh Giao Tiếp', 3, 2, 2000000),
('Lập trình Web', NULL, 2, 1500000); 

INSERT INTO students (full_name, date_of_birth, gender) VALUES 
('SV001', '2005-01-01', 'Male'), ('SV 02', '2005-02-15', 'Female'),
('SV003', '2005-03-20', 'Male'), ('SV 04', '2005-04-10', 'Female'),
('SV005', '2005-05-05', 'Male'), ('SV 06', '2005-06-12', 'Other'),
('SV007', '2005-07-25', 'Female'), ('SV 08', '2005-08-30', 'Male'),
('SV009', '2005-09-14', 'Female'), ('SV 10', '2005-10-01', 'Male');

INSERT INTO enrollments (student_id, course_id, enroll_date, score) VALUES 
(1, 1, '2026-01-10', 8.5), (2, 1, '2026-01-10', 7.0),
(3, 2, '2026-01-11', 9.0), (4, 2, '2026-01-11', 6.5),
(5, 3, '2026-01-12', 8.0), (6, 3, '2026-01-12', 7.5),
(7, 4, '2026-01-13', 9.5), (8, 4, '2026-01-13', 5.0),
(9, 5, '2026-01-14', 8.0), (10, 5, '2026-01-14', 7.0),
(1, 6, '2026-01-15', 8.0), (2, 6, '2026-01-15', 9.0),
(3, 3, '2026-01-16', 6.0),
(4, 1, '2026-01-17', NULL), 
(5, 2, '2026-01-17', NULL); 

-- BTTH 1:
UPDATE teachers
SET salary = salary * 1.1
WHERE id IN (
    SELECT DISTINCT teacher_id 
    FROM courses 
    WHERE course_name LIKE '%IT%' 
    AND teacher_id IS NOT NULL
);

-- BTTH 2: 
SELECT c.course_name AS 'Tên Khóa Học', t.full_name AS 'Tên Giảng Viên' 
FROM courses AS c
LEFT JOIN teachers AS t 
ON c.teacher_id = t.id;

SELECT * FROM students 
WHERE YEAR(date_of_birth) = 2005;

SELECT s.full_name AS 'Tên Sinh Viên', s.id AS 'Mã Sinh Viên', e.score AS 'Điểm thi'
FROM students AS s
JOIN enrollments AS e 
ON s.id = e.student_id
JOIN courses AS c 
ON e.course_id = c.id
WHERE c.course_name = 'Lập trình Web'
ORDER BY e.score DESC;

SELECT s.full_name AS 'Tên Sinh Viên', c.course_name AS 'Tên Khóa Học', t.full_name AS 'Tên Giảng Viên Phụ Trách'
FROM enrollments AS e
JOIN students AS s 
ON e.student_id = s.id
JOIN courses AS c 
ON e.course_id = c.id
LEFT JOIN teachers AS t 
ON c.teacher_id = t.id;

-- BTTH 3:
SELECT t.full_name AS 'Tên Giảng Viên', COUNT(c.id) AS 'Số lượng khóa học'
FROM teachers AS t
LEFT JOIN courses AS c 
ON t.id = c.teacher_id
GROUP BY t.id, t.full_name;

SELECT c.course_name AS 'Tên Khóa Học', COUNT(e.id) AS 'Số lượng SV', (COUNT(e.id) * c.tuition_fee) AS 'Tổng doanh thu'
FROM courses AS c
LEFT JOIN enrollments AS e 
ON c.id = e.course_id
GROUP BY c.id, c.course_name, c.tuition_fee;

SELECT s.full_name AS 'Tên Sinh Viên', COUNT(e.course_id) AS 'Số lượng môn học'
FROM students AS s
JOIN enrollments AS e 
ON s.id = e.student_id
GROUP BY s.id, s.full_name
HAVING COUNT(e.course_id) >= 3;

SELECT c.course_name AS 'Tên Khóa Học', AVG(e.score) AS 'Điểm trung bình'
FROM courses AS c
JOIN enrollments AS e 
ON c.id = e.course_id
GROUP BY c.id, c.course_name
HAVING AVG(e.score) < 5.0;

-- BTTH 4:
SELECT * FROM students 
WHERE date_of_birth > (SELECT date_of_birth FROM students WHERE id = 'SV001');

SELECT s.full_name AS 'Tên Sinh Viên', s.id AS 'Mã SV', e.score AS 'Điểm'
FROM students AS s
JOIN enrollments AS e 
ON s.id = e.student_id
JOIN courses AS c 
ON e.course_id = c.id
WHERE c.course_name = 'Tiếng Anh Giao Tiếp'
AND e.score = (SELECT MAX(score) FROM enrollments e2
    JOIN courses AS c2 
    ON e2.course_id = c2.id
    WHERE c2.course_name = 'Tiếng Anh Giao Tiếp'
);

SELECT s.* FROM students s
LEFT JOIN enrollments AS e 
ON s.id = e.student_id
WHERE e.student_id IS NULL;

DELETE FROM courses 
WHERE course_name = 'Triết Học';