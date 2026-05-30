CREATE DATABASE Enrollment_Student;
CREATE SCHEMA ES;
CREATE TABLE ES.Students(
    student_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100),
    major VARCHAR(50)
);

CREATE TABLE ES.Courses(
    course_id SERIAL PRIMARY KEY,
    course_name VARCHAR(100),
    credit INT
);

CREATE TABLE ES.Enrollments(
    student_id INT REFERENCES ES.Students(student_id),
    course_id INT REFERENCES ES.Courses(course_id),
    score NUMERIC(5,2)
);

INSERT INTO ES.Students (student_id, full_name, major)
VALUES
    (1, 'Nguyễn Văn An',   'Công nghệ thông tin'),
    (2, 'Trần Thị Bình',   'Kinh tế'),
    (3, 'Lê Quốc Cường',   'Công nghệ thông tin'),
    (4, 'Phạm Thị Dung',   'Kế toán'),
    (5, 'Hoàng Văn Em',    'Kinh tế'),
    (6, 'Nguyễn văn An',    'Công nghệ thông tin'),
    (7, 'Nguyễn văn An',    'Công nghệ thông tin');

INSERT INTO ES.Courses (course_id, course_name, credit)
VALUES
    (1, 'Lập trình Python',       3),
    (2, 'Cơ sở dữ liệu',          3),
    (3, 'Toán cao cấp',           2),
    (4, 'Kinh tế vi mô',          2),
    (5, 'Kế toán tài chính',      3),
    (6, 'Lập trình Python',      3),
    (7, 'Lập trình Python',      3);

INSERT INTO ES.Enrollments (student_id, course_id, score)
VALUES
    (1, 1, 8.5),   -- An  học Python
    (1, 2, 7.0),   -- An  học CSDL
    (2, 3, 6.5),   -- Bình học Toán
    (2, 4, 8.0),   -- Bình học Kinh tế
    (3, 1, 9.0),   -- Cường học Python
    (3, 2, 8.5),   -- Cường học CSDL
    (4, 5, 7.5),   -- Dung học Kế toán
    (4, 3, 6.0),   -- Dung học Toán
    (5, 4, 7.0),   -- Em  học Kinh tế
    (5, 5, 8.0),   -- Em  học Kế toán
    (6, 6, 8.5),   --
    (7, 7, 7.0),
    (7, 7, 8.5);

SELECT * FROM ES.Students;
SELECT * FROM ES.Courses;
SELECT * FROM ES.Enrollments;
--ALIAS:
--Liệt kê danh sách sinh viên cùng tên môn học và điểm
---dùng bí danh bảng ngắn (vd. s, c, e)
---và bí danh cột như Tên sinh viên, Môn học, Điểm
SELECT
    s.full_name   AS "Tên sinh viên",
    c.course_name AS "Môn học",
    e.score       AS "Điểm"
FROM ES.Enrollments e
         INNER JOIN ES.Students s ON e.student_id  = s.student_id
         INNER JOIN ES.Courses c ON c.course_id = e.student_id
WHERE (c.course_name, e.score) IN (
    SELECT c2.course_name, e2.score
    FROM ES.Enrollments e2
    INNER JOIN es.courses c2 on e2.course_id = c2.course_id
    GROUP BY c2.course_name, e2.score
    HAVING count(e2.score) > 1
);

---Aggregate Functions:
---Tính cho từng sinh viên:-
---Điểm trung bình
---Điểm cao nhất
---Điểm thấp nhất
SELECT s.full_name,
       AVG(e.score) as  "Điểm trung bình",
       MAX(e.score) as  "Điểm cao nhất",
       MIN(e.score) as  "Điểm thấp nhất"
FROM ES.Enrollments e
INNER JOIN es.students s on e.student_id = s.student_id
GROUP BY s.full_name;

---GROUP BY / HAVING:
---Tìm ngành học (major) có điểm trung bình cao hơn 7.5
SELECT s.major, AVG(e.score) "Điểm trung biình"
FROM ES.Students s
INNER JOIN es.enrollments e on s.student_id = e.student_id
GROUP BY s.major
HAVING AVG(e.score) > 7.5;

---JOIN:
---Liệt kê tất cả sinh viên, môn học, số tín chỉ và điểm (JOIN 3 bảng)
SELECT s.student_id, s.full_name, c.course_name, c.credit, e.score
FROM ES.Enrollments e
         INNER JOIN ES.Students s ON e.student_id  = s.student_id
         INNER JOIN ES.Courses c ON c.course_id = e.student_id;

---Subquery:
---Tìm sinh viên có điểm trung bình cao hơn điểm trung bình toàn trường
---Gợi ý: dùng AVG(score) trong subquery
SELECT s.student_id, s.full_name, MAX(e.score)
    FROM ES.Students s
INNER JOIN ES.Enrollments e ON e.student_id = s.student_id
GROUP BY s.student_id, s.full_name
HAVING MAX(e.score) > (
        SELECT AVG(e2.score)
        FROM ES.Enrollments e2
)
ORDER BY MAX(e.score) DESC
LIMIT 1;