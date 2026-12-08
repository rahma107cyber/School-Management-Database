/*
    School Management Database
    SQL Server (T-SQL)
    Fictional sample data for learning and portfolio use.
*/
IF DB_ID(N'SchoolManagementDB') IS NULL
    CREATE DATABASE SchoolManagementDB;
GO
USE SchoolManagementDB;
GO

DROP TABLE IF EXISTS Grades;
DROP TABLE IF EXISTS Enrollments;
DROP TABLE IF EXISTS Subjects;
DROP TABLE IF EXISTS Classes;
DROP TABLE IF EXISTS Teachers;
DROP TABLE IF EXISTS Students;
GO

CREATE TABLE Students (
    StudentID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    DateOfBirth DATE NULL,
    Gender NVARCHAR(10) NULL CHECK (Gender IN ('Female','Male')),
    GuardianPhone NVARCHAR(20) NULL,
    AdmissionDate DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE)
);

CREATE TABLE Teachers (
    TeacherID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(120) NULL UNIQUE,
    HireDate DATE NOT NULL,
    Specialization NVARCHAR(80) NOT NULL
);

CREATE TABLE Classes (
    ClassID INT IDENTITY(1,1) PRIMARY KEY,
    ClassName NVARCHAR(50) NOT NULL,
    AcademicYear NVARCHAR(20) NOT NULL,
    RoomNumber NVARCHAR(20) NULL,
    Capacity INT NOT NULL CHECK (Capacity > 0)
);

CREATE TABLE Subjects (
    SubjectID INT IDENTITY(1,1) PRIMARY KEY,
    SubjectName NVARCHAR(80) NOT NULL UNIQUE,
    TeacherID INT NOT NULL,
    CONSTRAINT FK_Subjects_Teachers FOREIGN KEY (TeacherID)
        REFERENCES Teachers(TeacherID)
);

CREATE TABLE Enrollments (
    EnrollmentID INT IDENTITY(1,1) PRIMARY KEY,
    StudentID INT NOT NULL,
    ClassID INT NOT NULL,
    EnrollmentDate DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    CONSTRAINT UQ_Enrollments_Student_Class UNIQUE (StudentID, ClassID),
    CONSTRAINT FK_Enrollments_Students FOREIGN KEY (StudentID)
        REFERENCES Students(StudentID),
    CONSTRAINT FK_Enrollments_Classes FOREIGN KEY (ClassID)
        REFERENCES Classes(ClassID)
);

CREATE TABLE Grades (
    GradeID INT IDENTITY(1,1) PRIMARY KEY,
    EnrollmentID INT NOT NULL,
    SubjectID INT NOT NULL,
    ExamName NVARCHAR(50) NOT NULL,
    Score DECIMAL(5,2) NOT NULL CHECK (Score >= 0 AND Score <= 100),
    ExamDate DATE NOT NULL,
    CONSTRAINT FK_Grades_Enrollments FOREIGN KEY (EnrollmentID)
        REFERENCES Enrollments(EnrollmentID),
    CONSTRAINT FK_Grades_Subjects FOREIGN KEY (SubjectID)
        REFERENCES Subjects(SubjectID),
    CONSTRAINT UQ_Grades_Exam UNIQUE (EnrollmentID, SubjectID, ExamName)
);
GO

INSERT INTO Students (FullName, DateOfBirth, Gender, GuardianPhone, AdmissionDate) VALUES
(N'Youssef Ahmed','2012-04-12','Male',N'01010000001','2024-09-01'),
(N'Mariam Samir','2012-08-23','Female',N'01010000002','2024-09-01'),
(N'Omar Khaled','2011-12-05','Male',N'01010000003','2023-09-01'),
(N'Farida Hany','2012-02-17','Female',N'01010000004','2024-09-01');

INSERT INTO Teachers (FullName, Email, HireDate, Specialization) VALUES
(N'Ahmed Mostafa',N'ahmed.teacher@example.com','2020-09-01',N'Mathematics'),
(N'Salma Adel',N'salma.teacher@example.com','2021-10-15',N'English'),
(N'Karim Nabil',N'karim.teacher@example.com','2019-08-20',N'Science');

INSERT INTO Classes (ClassName, AcademicYear, RoomNumber, Capacity) VALUES
(N'Grade 7 - A',N'2026/2027',N'101',30),
(N'Grade 7 - B',N'2026/2027',N'102',30),
(N'Grade 8 - A',N'2026/2027',N'201',28);

INSERT INTO Subjects (SubjectName, TeacherID) VALUES
(N'Mathematics',1),(N'English',2),(N'Science',3);

INSERT INTO Enrollments (StudentID, ClassID, EnrollmentDate) VALUES
(1,1,'2026-09-01'),(2,1,'2026-09-01'),
(3,3,'2026-09-01'),(4,2,'2026-09-01');

INSERT INTO Grades (EnrollmentID, SubjectID, ExamName, Score, ExamDate) VALUES
(1,1,N'Term 1 Exam',88.50,'2026-11-10'),
(1,2,N'Term 1 Exam',91.00,'2026-11-11'),
(2,1,N'Term 1 Exam',94.00,'2026-11-10'),
(2,3,N'Term 1 Exam',89.50,'2026-11-12'),
(3,1,N'Term 1 Exam',76.00,'2026-11-10'),
(4,2,N'Term 1 Exam',85.00,'2026-11-11');
GO

-- 1. List students with their class.
SELECT s.StudentID, s.FullName, c.ClassName, c.AcademicYear
FROM Students AS s
JOIN Enrollments AS e ON e.StudentID = s.StudentID
JOIN Classes AS c ON c.ClassID = e.ClassID
ORDER BY c.ClassName, s.FullName;

-- 2. Show subjects and their teachers.
SELECT sub.SubjectName, t.FullName AS TeacherName, t.Specialization
FROM Subjects AS sub
JOIN Teachers AS t ON t.TeacherID = sub.TeacherID;

-- 3. Display student grades.
SELECT s.FullName AS StudentName, sub.SubjectName, g.ExamName,
       g.Score, g.ExamDate
FROM Grades AS g
JOIN Enrollments AS e ON e.EnrollmentID = g.EnrollmentID
JOIN Students AS s ON s.StudentID = e.StudentID
JOIN Subjects AS sub ON sub.SubjectID = g.SubjectID
ORDER BY s.FullName, sub.SubjectName;

-- 4. Calculate each student's average score.
SELECT s.StudentID, s.FullName, AVG(g.Score) AS AverageScore
FROM Students AS s
JOIN Enrollments AS e ON e.StudentID = s.StudentID
JOIN Grades AS g ON g.EnrollmentID = e.EnrollmentID
GROUP BY s.StudentID, s.FullName
ORDER BY AverageScore DESC;

-- 5. Count enrolled students in each class.
SELECT c.ClassName, COUNT(e.StudentID) AS StudentCount
FROM Classes AS c
LEFT JOIN Enrollments AS e ON e.ClassID = c.ClassID
GROUP BY c.ClassID, c.ClassName
ORDER BY c.ClassName;
GO
