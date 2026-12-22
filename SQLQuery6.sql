USE Academy;
GO

SELECT DISTINCT LR.Name
FROM LectureRooms LR
JOIN Schedules S ON S.LectureRoomId = LR.Id
JOIN Lectures L ON L.Id = S.LectureId
JOIN Teachers T ON T.Id = L.TeacherId
WHERE T.Name = 'Edward'
AND T.Surname = 'Hopper';
GO

SELECT DISTINCT T.Surname
FROM Teachers T
JOIN Assistants A ON A.TeacherId = T.Id
JOIN Lectures L ON L.TeacherId = T.Id
JOIN GroupsLectures GL ON GL.LectureId = L.Id
JOIN Groups G ON G.Id = GL.GroupId
WHERE G.Name = 'F505';
GO

SELECT DISTINCT S.Name
FROM Subjects S
JOIN Lectures L ON L.SubjectId = S.Id
JOIN Teachers T ON T.Id = L.TeacherId
JOIN GroupsLectures GL ON GL.LectureId = L.Id
JOIN Groups G ON G.Id = GL.GroupId
WHERE T.Name = 'Alex'
AND T.Surname = 'Carmack'
AND G.Year = 5;
GO

SELECT T.Surname
FROM Teachers T
WHERE NOT EXISTS
(
    SELECT 1
    FROM Lectures L
    JOIN Schedules S ON S.LectureId = L.Id
    WHERE L.TeacherId = T.Id
    AND S.DayOfWeek = 1
);
GO

SELECT LR.Name, LR.Building
FROM LectureRooms LR
WHERE NOT EXISTS
(
    SELECT 1
    FROM Schedules S
    WHERE S.LectureRoomId = LR.Id
    AND S.DayOfWeek = 3
    AND S.Week = 2
    AND S.Class = 3
);
GO

SELECT DISTINCT T.Name, T.Surname
FROM Teachers T
JOIN Deans Dn ON Dn.TeacherId = T.Id
JOIN Faculties F ON F.DeanId = Dn.Id
WHERE F.Name = 'Computer Science'
AND NOT EXISTS
(
    SELECT 1
    FROM Curators C
    JOIN GroupsCurators GC ON GC.CuratorId = C.Id
    JOIN Groups G ON G.Id = GC.GroupId
    JOIN Departments Dep ON Dep.Id = G.DepartmentId
    WHERE C.TeacherId = T.Id
    AND Dep.Name = 'Software Development'
);
GO

SELECT Building FROM Faculties
UNION
SELECT Building FROM Departments
UNION
SELECT Building FROM LectureRooms;
GO

SELECT T.Name, T.Surname,
    CASE
        WHEN D.Id IS NOT NULL THEN 1
        WHEN H.Id IS NOT NULL THEN 2
        WHEN C.Id IS NOT NULL THEN 4
        WHEN A.Id IS NOT NULL THEN 5
        ELSE 3
    END AS TeacherOrder
FROM Teachers T
LEFT JOIN Deans D ON D.TeacherId = T.Id
LEFT JOIN Heads H ON H.TeacherId = T.Id
LEFT JOIN Curators C ON C.TeacherId = T.Id
LEFT JOIN Assistants A ON A.TeacherId = T.Id
ORDER BY TeacherOrder;
GO

SELECT DISTINCT S.DayOfWeek
FROM Schedules S
JOIN LectureRooms LR ON LR.Id = S.LectureRoomId
WHERE LR.Building = 6
AND LR.Name IN ('A311', 'A104');
GO
