USE Univercity;
GO

SELECT Building
FROM Departments
GROUP BY Building
HAVING SUM(Financing) > 100000;
GO

SELECT GroupName
FROM Groups
WHERE Year = 5
AND DepartmentId = (
    SELECT Id
    FROM Departments
    WHERE DepartmentName = N'РПЗ'
)
AND Id IN (
    SELECT GroupId
    FROM GroupsLectures
    WHERE LectureId IN (
        SELECT Id
        FROM Lectures
        WHERE LectureDate >= '2026-09-01'
        AND LectureDate < '2026-09-08'
    )
    GROUP BY GroupId
    HAVING COUNT(*) > 10
);
GO

SELECT GroupName
FROM Groups
WHERE Id IN (
    SELECT GroupId
    FROM Students
    GROUP BY GroupId
    HAVING AVG(CAST(Rating AS FLOAT)) > (
        SELECT AVG(CAST(Rating AS FLOAT))
        FROM Students
        WHERE GroupId = (
            SELECT Id
            FROM Groups
            WHERE GroupName = 'D221'
        )
    )
);
GO

SELECT FirstName, Surname
FROM Teachers
WHERE Salary > (
    SELECT AVG(Salary)
    FROM Teachers
    WHERE IsProfessor = 1
);
GO

SELECT GroupName
FROM Groups
WHERE Id IN (
    SELECT GroupId
    FROM GroupsCurators
    GROUP BY GroupId
    HAVING COUNT(CuratorId) > 1
);
GO

SELECT GroupName
FROM Groups
WHERE Id IN (
    SELECT GroupId
    FROM Students
    GROUP BY GroupId
    HAVING AVG(CAST(Rating AS FLOAT)) < (
        SELECT MIN(AverageRating)
        FROM (
            SELECT AVG(CAST(S.Rating AS FLOAT)) AS AverageRating
            FROM Students AS S
            JOIN Groups AS G ON S.GroupId = G.Id
            WHERE G.Year = 5
            GROUP BY G.Id
        ) AS GroupRatings
    )
);
GO

SELECT F.Name
FROM Faculties AS F
WHERE (
    SELECT SUM(D.Financing)
    FROM Departments AS D
    WHERE D.FacultyId = F.Id
) > (
    SELECT SUM(Financing)
    FROM Departments
    WHERE FacultyId = (
        SELECT Id
        FROM Faculties
        WHERE Name = N'Комп’ютерних наук'
    )
);
GO

SELECT
    S.Name AS SubjectName,
    T.FirstName,
    T.Surname
FROM Lectures AS L
JOIN Subjects AS S ON L.SubjectId = S.Id
JOIN Teachers AS T ON L.TeacherId = T.Id
GROUP BY
    S.Id, S.Name,
    T.Id, T.FirstName, T.Surname
HAVING COUNT(L.Id) = (
    SELECT MAX(TeacherLectureCount)
    FROM (
        SELECT COUNT(L2.Id) AS TeacherLectureCount
        FROM Lectures AS L2
        WHERE L2.SubjectId = S.Id
        GROUP BY L2.TeacherId
    ) AS LectureCounts
);
GO

SELECT S.Name AS SubjectName
FROM Subjects AS S
JOIN Lectures AS L ON S.Id = L.SubjectId
GROUP BY S.Id, S.Name
HAVING COUNT(L.Id) = (
    SELECT MIN(LectureCount)
    FROM (
        SELECT COUNT(Id) AS LectureCount
        FROM Lectures
        GROUP BY SubjectId
    ) AS SubjectCounts
);
GO

SELECT
    (SELECT COUNT(*)
     FROM Students AS S
     JOIN Groups AS G ON S.GroupId = G.Id
     JOIN Departments AS D ON G.DepartmentId = D.Id
     WHERE D.DepartmentName = N'РПЗ') AS StudentCount,

    (SELECT COUNT(DISTINCT L.SubjectId)
     FROM Lectures AS L
     JOIN GroupsLectures AS GL ON L.Id = GL.LectureId
     JOIN Groups AS G ON GL.GroupId = G.Id
     JOIN Departments AS D ON G.DepartmentId = D.Id
     WHERE D.DepartmentName = N'РПЗ') AS SubjectCount;
GO