CREATE DATABASE IF NOT EXISTS QLSinhVien;
USE QLSinhVien;

CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    CourseID VARCHAR(6),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID),
    Score DECIMAL(4,2)
);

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
('CS101', 'C Programming', 3),
('C00001', 'Database Systems', 4), 
('BA201', 'Principles of Marketing', 3),
('ACC301', 'Financial Accounting', 3),
('CS103', 'Java Programming', 4);

INSERT INTO Enrollment (StudentID, CourseID, Score) VALUES
('S00001', 'CS101', 8.5),
('S00001', 'C00001', 7.0), 
('S00002', 'CS101', 9.0),
('S00002', 'CS103', 8.0),
('S00005', 'C00001', 6.5), 
('S00008', 'CS101', 7.5),
('S00003', 'BA201', 8.0),
('S00006', 'BA201', 7.5),
('S00004', 'ACC301', 9.5),
('S00007', 'ACC301', 8.0);

-- Câu 1: 
CREATE VIEW ViewStudentBasic AS
SELECT s.StudentID, s.FullName, d.DeptName
FROM Student s
JOIN Department d ON s.DeptID = d.DeptID;

SELECT * FROM ViewStudentBasic;

-- Câu 2:
CREATE INDEX idxFullName ON Student(FullName);

-- Câu 3:
DELIMITER //
CREATE PROCEDURE GetStudentsIT()
BEGIN
    SELECT s.StudentID, s.FullName, s.Gender, s.BirthDate, s.DeptID, d.DeptName
    FROM Student s
    JOIN Department d ON s.DeptID = d.DeptID
    WHERE d.DeptName = 'Information Technology';
END //
DELIMITER ;
CALL GetStudentsIT();

-- Câu 4:
CREATE VIEW ViewStudentCountByDept AS
SELECT d.DeptName, COUNT(s.StudentID) AS TotalStudents
FROM Department d
LEFT JOIN Student s ON d.DeptID = s.DeptID
GROUP BY d.DeptID, d.DeptName;

SELECT DeptName, TotalStudents 
FROM ViewStudentCountByDept
WHERE TotalStudents = (SELECT MAX(TotalStudents) FROM ViewStudentCountByDept);

-- Câu 5: 
DELIMITER //
CREATE PROCEDURE GetTopScoreStudent(IN varCourseID VARCHAR(6))
BEGIN
    SELECT s.StudentID, s.FullName, e.Score
    FROM Student s
    JOIN Enrollment e ON s.StudentID = e.StudentID
    WHERE e.CourseID = varCourseID
    ORDER BY e.Score DESC
    LIMIT 1;
END //
DELIMITER ;
CALL GetTopScoreStudent('C00001');

-- Câu 6
CREATE VIEW ViewITEnrollmentDB AS
SELECT e.StudentID, e.CourseID, e.Score
FROM Enrollment e
JOIN Student s ON e.StudentID = s.StudentID
WHERE s.DeptID = 'IT' AND e.CourseID = 'C00001'
WITH CHECK OPTION;

DELIMITER //
CREATE PROCEDURE UpdateScoreITDB(
    IN varStudentID VARCHAR(6),
    INOUT inoutNewScore DECIMAL(4,2)
)
BEGIN
    IF inoutNewScore > 10 THEN
        SET inoutNewScore = 10;
    END IF;
    UPDATE ViewITEnrollmentDB
    SET Score = inoutNewScore
    WHERE StudentID = varStudentID;
END //
DELIMITER ;

SET @newScore = 12.5; 
CALL UpdateScoreITDB('S00001', @newScore);

SELECT @newScore AS DiemSauCapNhat;

SELECT * FROM ViewITEnrollmentDB;