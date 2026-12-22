USE Univercity;
GO

-- 1
SELECT T.FirstName, T.Surname, G.GroupName
FROM Teachers T
CROSS JOIN Groups G;

-- 2
SELECT
    F.Name AS FacultyName,
    F.Financing AS FacultyFinancing,
    SUM(D.Financing) AS DepartmentsFinancing
FROM Faculties F
INNER JOIN Departments D ON F.Id = D.FacultyId
GROUP BY F.Id, F.Name, F.Financing
HAVING SUM(D.Financing) > F.Financing;

-- 3
SELECT C.Surname, G.GroupName
FROM Curators C
INNER JOIN GroupsCurators GC ON C.Id = GC.CuratorId
INNER JOIN Groups G ON GC.GroupId = G.Id;

-- 4
SELECT DISTINCT T.Surname
FROM Teachers T
INNER JOIN Lectures L ON T.Id = L.TeacherId
INNER JOIN GroupsLectures GL ON L.Id = GL.LectureId
INNER JOIN Groups G ON GL.GroupId = G.Id
WHERE G.GroupName = N'P107';

-- 5
SELECT DISTINCT T.Surname, F.Name AS FacultyName
FROM Teachers T
INNER JOIN Lectures L ON T.Id = L.TeacherId
INNER JOIN TeachersOnDepartment TD ON T.Id = TD.TeacherId
INNER JOIN Departments D ON TD.DepartmentId = D.Id
INNER JOIN Faculties F ON D.FacultyId = F.Id;

-- 6
SELECT D.DepartmentName, G.GroupName
FROM Departments D
INNER JOIN Groups G ON D.Id = G.DepartmentId;

-- 7
SELECT DISTINCT S.Name AS SubjectName
FROM Teachers T
INNER JOIN Lectures L ON T.Id = L.TeacherId
INNER JOIN Subjects S ON L.SubjectId = S.Id
WHERE T.FirstName = N'Samantha'
  AND T.Surname = N'Adams';

-- 8
SELECT DISTINCT D.DepartmentName
FROM Departments D
INNER JOIN TeachersOnDepartment TD ON D.Id = TD.DepartmentId
INNER JOIN Teachers T ON TD.TeacherId = T.Id
INNER JOIN Lectures L ON T.Id = L.TeacherId
INNER JOIN Subjects S ON L.SubjectId = S.Id
WHERE S.Name = N'Бази даних';

-- 9
SELECT G.GroupName
FROM Groups G
INNER JOIN Departments D ON G.DepartmentId = D.Id
INNER JOIN Faculties F ON D.FacultyId = F.Id
WHERE F.Name = N'Комп’ютерних наук';

-- 10
SELECT G.GroupName, F.Name AS FacultyName
FROM Groups G
INNER JOIN Departments D ON G.DepartmentId = D.Id
INNER JOIN Faculties F ON D.FacultyId = F.Id
WHERE G.Year = 5;

-- 11
SELECT
    T.Surname,
    S.Name AS SubjectName,
    G.GroupName
FROM Teachers T
INNER JOIN Lectures L ON T.Id = L.TeacherId
INNER JOIN Subjects S ON L.SubjectId = S.Id
INNER JOIN GroupsLectures GL ON L.Id = GL.LectureId
INNER JOIN Groups G ON GL.GroupId = G.Id
WHERE L.LectureRoom = N'B103';