CREATE DATABASE StudentDB;
USE StudentDB;

-- 1. Bảng Khoa
CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

-- 2. Bảng SinhVien
CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

-- 3. Bảng MonHoc
CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

-- 4. Bảng DangKy
CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2), 
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Chèn dữ liệu mẫu
INSERT INTO Department VALUES
('IT','Information Technology'),
('BA','Business Administration'),
('ACC','Accounting');

INSERT INTO Student VALUES
('S00001','Nguyen An','Male','2003-05-10','IT'),
('S00002','Tran Binh','Male','2003-06-15','IT'),
('S00003','Le Hoa','Female','2003-08-20','BA'),
('S00004','Pham Minh','Male','2002-12-12','ACC'),
('S00005','Vo Lan','Female','2003-03-01','IT'),
('S00006','Do Hung','Male','2002-11-11','BA'),
('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
('S00008','Tran Phuc','Male','2003-09-09','IT');

INSERT INTO Course (CourseID, CourseName, Credits) VALUES
('CS101', 'Introduction to Programming', 3),
('DB201', 'Database Systems', 4),
('MGT11', 'Principles of Management', 3),
('ACC01', 'Financial Accounting', 3),
('MAT01', 'Advanced Mathematics', 3);

INSERT INTO Enrollment (StudentID, CourseID, Score) VALUES
('S00001', 'CS101', 8.5),
('S00001', 'DB201', 7.0),
('S00002', 'CS101', 9.0),
('S00002', 'MAT01', 6.5),
('S00005', 'CS101', 7.5),
('S00005', 'DB201', 9.5),
('S00008', 'MAT01', 8.0),

('S00003', 'MGT11', 8.0),
('S00003', 'MAT01', 7.5),
('S00006', 'MGT11', 5.5),
('S00006', 'ACC01', 6.0),

('S00004', 'ACC01', 9.0),
('S00004', 'MAT01', 4.5),
('S00007', 'ACC01', 7.0),
('S00007', 'MGT11', 8.5);

-- PHẦN A: CƠ BẢN
-- Câu 1:Tạo View ViewStudentBasic hiển thị: StudentID, FullName, và DeptName. Sau đó viết lệnh truy vấn toàn bộ dữ liệu từ View này.
CREATE VIEW ViewStudentBasic AS (
	SELECT StudentID, FullName, DeptName 
    FROM Student s
    JOIN Department d
    ON s.DeptID = d.DeptID
);

-- Câu 2: Tạo một Regular Index tên là idxFullName cho cột FullName của bảng Student.
CREATE INDEX idxFullName ON Student(FullName);

-- Câu 3: Viết Stored Procedure GetStudentsIT (không có tham số)
DELIMITER //
CREATE PROCEDURE GetStudentsIT ()
BEGIN 
	SELECT * FROM Student s
    JOIN Department d
    ON s.DeptID = d.DeptID
    WHERE DeptName = 'Information Technology';
END //
DELIMITER ;

CALL GetStudentsIT ();

-- Câu 4: 
-- a) Tạo View ViewStudentCountByDept hiển thị: DeptName, TotalStudents (số lượng sinh viên của mỗi khoa).
CREATE VIEW ViewStudentCountByDept AS (
	SELECT DeptName, COUNT(s.StudentID) AS TotalStudents  FROM Student s
    JOIN Department d
    ON s.DeptID = d.DeptID
    GROUP BY DeptName
);

-- b) Từ View trên, viết truy vấn hiển thị khoa có nhiều sinh viên nhất.
SELECT * FROM ViewStudentCountByDept
ORDER BY TotalStudents DESC
LIMIT 1;

-- Câu 5: 
-- a) Viết Stored Procedure GetTopScoreStudent với tham số: IN varCourseID VARCHAR(6).
DELIMITER //
CREATE PROCEDURE GetTopScoreStudent (
	IN varCourseID VARCHAR(6)
)
BEGIN
	SELECT Max(Score) FROM Enrollment
    WHERE varCourseID = CourseID;
END //
DELIMITER ;

-- b) Gọi thủ tục trên để tìm sinh viên có điểm cao nhất môn Database Systems mã DB201
CALL GetTopScoreStudent('DB201');

-- Câu 6:
-- a) Tạo VIEW: Tạo View ViewITEnrollmentDB hiển thị các sinh viên thuộc khoa IT đăng ký môn DB201. View phải có ràng buộc WITH CHECK OPTION.
CREATE VIEW ViewITEnrollmentDB AS (
	SELECT s.StudentID, s.FullName, d.DeptID, e.CourseID, e.Score FROM Student s
    JOIN Department d
    ON d.DeptID = s.DeptID
    
    JOIN Enrollment e
    ON e.StudentID = s.StudentID
    WHERE d.DeptID = 'IT' AND e.CourseID = 'DB201'
)
WITH CHECK OPTION;

-- b) Viết Stored Procedure: Tạo thủ tục UpdateScoreITDB với các tham số:
DELIMITER //
CREATE PROCEDURE UpdateScoreITDB (
	IN varStudentID VARCHAR(6),
	INOUT inoutNewScore DECIMAL(4,2)
)
BEGIN
	IF inoutNewScore > 10 THEN
		SET inoutNewScore = 10;
	ELSE
		UPDATE ViewITEnrollmentDB 
        SET Score
        WHERE StudentID = varStudentID ;
	END IF;
END //
DELIMITER ;

