USE Univercity;
GO

SELECT D.DepartmentName, COUNT(TD.TeacherId) AS TeachersCount
FROM Departments D
JOIN TeachersOnDepartment TD ON TD.DepartmentId = D.Id
WHERE D.DepartmentName = N'РПЗ'
GROUP BY D.DepartmentName;

SELECT D.DepartmentName, T.FirstName, T.Surname
FROM Departments D
JOIN TeachersOnDepartment TD ON TD.DepartmentId = D.Id
JOIN Teachers T ON T.Id = TD.TeacherId
WHERE D.DepartmentName = N'РПЗ';

SELECT CONCAT(T.FirstName, ' ', T.Surname) AS FullName,
       COUNT(L.Id) AS LecturesCount
FROM Teachers T
JOIN Lectures L ON L.TeacherId = T.Id
WHERE T.FirstName = N'Вікторія'
  AND T.Surname = N'Сушко'
GROUP BY T.FirstName, T.Surname;

SELECT L.*
FROM Lectures L
JOIN Teachers T ON T.Id = L.TeacherId
WHERE T.FirstName = N'Вікторія'
  AND T.Surname = N'Сушко';

SELECT LectureRoom, COUNT(*) AS LecturesCount
FROM Lectures
WHERE LectureRoom = N'Ауд. 101'
GROUP BY LectureRoom;

SELECT *
FROM Lectures
WHERE LectureRoom = N'Ауд. 101';

SELECT LectureRoom, COUNT(*) AS LecturesCount
FROM Lectures
GROUP BY LectureRoom;

SELECT LectureRoom, Id
FROM Lectures
ORDER BY LectureRoom;

SELECT CONCAT(T.FirstName, ' ', T.Surname) AS FullName,
       COUNT(DISTINCT S.Id) AS StudentsCount
FROM Teachers T
JOIN Lectures L ON L.TeacherId = T.Id
JOIN GroupsLectures GL ON GL.LectureId = L.Id
JOIN Groups G ON G.Id = GL.GroupId
JOIN Students S ON S.GroupId = G.Id
WHERE T.FirstName = N'Вікторія'
  AND T.Surname = N'Сушко'
GROUP BY T.FirstName, T.Surname;

SELECT S.Id, S.FirstName, S.Surname, G.GroupName
FROM Teachers T
JOIN Lectures L ON L.TeacherId = T.Id
JOIN GroupsLectures GL ON GL.LectureId = L.Id
JOIN Groups G ON G.Id = GL.GroupId
JOIN Students S ON S.GroupId = G.Id
WHERE T.FirstName = N'Вікторія'
  AND T.Surname = N'Сушко';

SELECT F.Name, AVG(T.Salary) AS AverageSalary
FROM Faculties F
JOIN Departments D ON D.FacultyId = F.Id
JOIN TeachersOnDepartment TD ON TD.DepartmentId = D.Id
JOIN Teachers T ON T.Id = TD.TeacherId
WHERE F.Name = N'Комп’ютерних наук'
GROUP BY F.Name;

SELECT T.FirstName, T.Surname, T.Salary
FROM Faculties F
JOIN Departments D ON D.FacultyId = F.Id
JOIN TeachersOnDepartment TD ON TD.DepartmentId = D.Id
JOIN Teachers T ON T.Id = TD.TeacherId
WHERE F.Name = N'Комп’ютерних наук';

SELECT
    MIN(StudentCount) AS MinStudents,
    MAX(StudentCount) AS MaxStudents
FROM (
    SELECT G.Id, COUNT(S.Id) AS StudentCount
    FROM Groups G
    LEFT JOIN Students S ON S.GroupId = G.Id
    GROUP BY G.Id
) AS GroupCounts;

SELECT G.GroupName, COUNT(S.Id) AS StudentCount
FROM Groups G
LEFT JOIN Students S ON S.GroupId = G.Id
GROUP BY G.GroupName;

SELECT AVG(Financing) AS AverageFinancing
FROM Departments;

SELECT DepartmentName, Financing
FROM Departments;

SELECT CONCAT(T.FirstName, ' ', T.Surname) AS FullName,
       COUNT(DISTINCT L.SubjectId) AS SubjectsCount
FROM Teachers T
LEFT JOIN Lectures L ON L.TeacherId = T.Id
GROUP BY T.Id, T.FirstName, T.Surname;

SELECT T.FirstName, T.Surname, L.SubjectId
FROM Teachers T
LEFT JOIN Lectures L ON L.TeacherId = T.Id
ORDER BY T.Id;

SELECT DayOfWeek, COUNT(*) AS LecturesCount
FROM Lectures
GROUP BY DayOfWeek
ORDER BY DayOfWeek;

SELECT L.LectureRoom,
       COUNT(DISTINCT TD.DepartmentId) AS DepartmentsCount
FROM Lectures L
JOIN TeachersOnDepartment TD ON TD.TeacherId = L.TeacherId
GROUP BY L.LectureRoom;

SELECT DISTINCT L.LectureRoom, D.DepartmentName
FROM Lectures L
JOIN TeachersOnDepartment TD ON TD.TeacherId = L.TeacherId
JOIN Departments D ON D.Id = TD.DepartmentId
ORDER BY L.LectureRoom;

SELECT F.Name,
       COUNT(DISTINCT L.SubjectId) AS SubjectsCount
FROM Faculties F
JOIN Departments D ON D.FacultyId = F.Id
JOIN TeachersOnDepartment TD ON TD.DepartmentId = D.Id
JOIN Lectures L ON L.TeacherId = TD.TeacherId
GROUP BY F.Id, F.Name;

SELECT DISTINCT F.Name, Sb.Name AS SubjectName
FROM Faculties F
JOIN Departments D ON D.FacultyId = F.Id
JOIN TeachersOnDepartment TD ON TD.DepartmentId = D.Id
JOIN Lectures L ON L.TeacherId = TD.TeacherId
JOIN Subjects Sb ON Sb.Id = L.SubjectId
ORDER BY F.Name;

SELECT CONCAT(T.FirstName, ' ', T.Surname) AS FullName,
       L.LectureRoom,
       COUNT(L.Id) AS LecturesCount
FROM Teachers T
JOIN Lectures L ON L.TeacherId = T.Id
GROUP BY T.Id, T.FirstName, T.Surname, L.LectureRoom
ORDER BY FullName, L.LectureRoom;

SELECT T.FirstName, T.Surname, L.LectureRoom, L.Id
FROM Teachers T
JOIN Lectures L ON L.TeacherId = T.Id
ORDER BY T.Id, L.LectureRoom;