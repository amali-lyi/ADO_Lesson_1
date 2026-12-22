
USE Academy;
GO

-- 1
CREATE OR ALTER FUNCTION dbo.GetTotalStudents()
RETURNS INT
AS
BEGIN
    DECLARE @Total INT;

    SELECT @Total = COUNT(DISTINCT Id)
    FROM Students;

    RETURN @Total;
END;
GO

SELECT dbo.GetTotalStudents() AS TotalStudents;
GO

-- 2
CREATE OR ALTER FUNCTION dbo.GetAverageStudentsByFaculty
(
    @FacultyName NVARCHAR(100)
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @Average DECIMAL(10,2);

    SELECT @Average = AVG(CAST(StudentCount AS DECIMAL(10,2)))
    FROM
    (
        SELECT COUNT(s.Id) AS StudentCount
        FROM Groups g
        INNER JOIN Departments d ON g.DepartmentId = d.Id
        INNER JOIN Faculties f ON d.FacultyId = f.Id
        LEFT JOIN Students s ON s.GroupId = g.Id
        WHERE f.Name = @FacultyName
        GROUP BY g.Id
    ) AS GroupCounts;

    RETURN @Average;
END;
GO

SELECT dbo.GetAverageStudentsByFaculty(N'Комп' + N'ютерних наук')
AS AverageStudents;
GO

-- 3
CREATE OR ALTER FUNCTION dbo.GetStudentsByDepartment()
RETURNS TABLE
AS
RETURN
(
    SELECT
        d.Name AS DepartmentName,
        SUM(g.StudentCount) AS TotalStudents,
        AVG(CAST(g.StudentCount AS DECIMAL(10,2))) AS AverageStudents
    FROM Departments d
    INNER JOIN
    (
        SELECT
            gr.DepartmentId,
            COUNT(s.Id) AS StudentCount
        FROM Groups gr
        LEFT JOIN Students s ON s.GroupId = gr.Id
        GROUP BY gr.Id, gr.DepartmentId
    ) AS g ON d.Id = g.DepartmentId
    GROUP BY d.Name
);
GO

SELECT * FROM dbo.GetStudentsByDepartment();
GO

-- 4
CREATE OR ALTER FUNCTION dbo.GetLastStudent()
RETURNS TABLE
AS
RETURN
(
    SELECT TOP 1
        s.Id,
        s.Name,
        s.Surname,
        g.Name AS GroupName,
        f.Name AS FacultyName
    FROM Students s
    INNER JOIN Groups g ON s.GroupId = g.Id
    INNER JOIN Departments d ON g.DepartmentId = d.Id
    INNER JOIN Faculties f ON d.FacultyId = f.Id
    ORDER BY s.Id DESC
);
GO

SELECT * FROM dbo.GetLastStudent();
GO

-- 5
CREATE OR ALTER FUNCTION dbo.GetFirstStudent()
RETURNS TABLE
AS
RETURN
(
    SELECT TOP 1
        s.Id,
        s.Name,
        s.Surname,
        g.Name AS GroupName,
        f.Name AS FacultyName
    FROM Students s
    INNER JOIN Groups g ON s.GroupId = g.Id
    INNER JOIN Departments d ON g.DepartmentId = d.Id
    INNER JOIN Faculties f ON d.FacultyId = f.Id
    ORDER BY s.Id ASC
);
GO

SELECT * FROM dbo.GetFirstStudent();
GO

-- 6
CREATE OR ALTER FUNCTION dbo.GetStudentsByFacultyAndDepartment
(
    @FacultyName NVARCHAR(100),
    @DepartmentName NVARCHAR(100)
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        s.Id,
        s.Name,
        s.Surname,
        g.Name AS GroupName,
        f.Name AS FacultyName,
        d.Name AS DepartmentName
    FROM Students s
    INNER JOIN Groups g ON s.GroupId = g.Id
    INNER JOIN Departments d ON g.DepartmentId = d.Id
    INNER JOIN Faculties f ON d.FacultyId = f.Id
    WHERE f.Name = @FacultyName
      AND d.Name = @DepartmentName
);
GO

SELECT *
FROM dbo.GetStudentsByFacultyAndDepartment
(
    N'Комп''ютерних наук',
    N'Інформаційних технологій'
);
GO

-- 7
CREATE OR ALTER FUNCTION dbo.GetStudentsByYear
(
    @Year INT
)
RETURNS @Result TABLE
(
    Id INT,
    Name NVARCHAR(100),
    Surname NVARCHAR(100),
    GroupName NVARCHAR(100),
    Year INT,
    FacultyName NVARCHAR(100)
)
AS
BEGIN
    INSERT INTO @Result
    SELECT
        s.Id,
        s.Name,
        s.Surname,
        g.Name,
        g.Year,
        f.Name
    FROM Students s
    INNER JOIN Groups g ON s.GroupId = g.Id
    INNER JOIN Departments d ON g.DepartmentId = d.Id
    INNER JOIN Faculties f ON d.FacultyId = f.Id
    WHERE g.Year = @Year;

    RETURN;
END;
GO

SELECT * FROM dbo.GetStudentsByYear(1);
GO

-- 8
CREATE OR ALTER TRIGGER dbo.trg_Students_Insert
ON Students
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE s
    SET
        s.Name = i.Name,
        s.Surname = i.Surname,
        s.GroupId = i.GroupId
    FROM Students s
    INNER JOIN inserted i
        ON s.Name = i.Name
        AND s.Surname = i.Surname
        AND s.GroupId = i.GroupId;

    INSERT INTO Students (Name, Surname, GroupId)
    SELECT i.Name, i.Surname, i.GroupId
    FROM inserted i
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM Students s
        WHERE s.Name = i.Name
          AND s.Surname = i.Surname
          AND s.GroupId = i.GroupId
    );
END;
GO

DECLARE @GroupId INT;

SELECT TOP 1 @GroupId = Id
FROM Groups
ORDER BY Id;

INSERT INTO Students (Name, Surname, GroupId)
VALUES (N'TestStudent', N'Trigger', @GroupId);

INSERT INTO Students (Name, Surname, GroupId)
VALUES (N'TestStudent', N'Trigger', @GroupId);

SELECT *
FROM Students
WHERE Name = N'TestStudent'
  AND Surname = N'Trigger';
GO

-- 9
IF OBJECT_ID('dbo.LecturersArchive', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.LecturersArchive
    (
        Id INT,
        Name NVARCHAR(100),
        Surname NVARCHAR(100),
        DepartmentId INT,
        DeletedDate DATETIME
    );
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_Lecturers_Delete
ON Lecturers
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO LecturersArchive
    (
        Id,
        Name,
        Surname,
        DepartmentId,
        DeletedDate
    )
    SELECT
        Id,
        Name,
        Surname,
        DepartmentId,
        GETDATE()
    FROM deleted;
END;
GO

DECLARE @DepartmentId INT;
DECLARE @ArchiveId INT;

SELECT TOP 1 @DepartmentId = Id
FROM Departments
ORDER BY Id;

INSERT INTO Lecturers (Name, Surname, DepartmentId)
VALUES (N'TestArchive', N'Trigger', @DepartmentId);

SET @ArchiveId = SCOPE_IDENTITY();

DELETE FROM Lecturers
WHERE Id = @ArchiveId;

SELECT *
FROM LecturersArchive
WHERE Id = @ArchiveId;
GO

-- 10
CREATE OR ALTER TRIGGER dbo.trg_Lecturers_Insert
ON Lecturers
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT i.DepartmentId
        FROM inserted i
        GROUP BY i.DepartmentId
        HAVING
            (
                SELECT COUNT(*)
                FROM Lecturers l
                WHERE l.DepartmentId = i.DepartmentId
            ) + COUNT(*) > 5
    )
    BEGIN
        RAISERROR
        (
            N'Помилка: на кафедрі не може працювати більше 5 викладачів!',
            16,
            1
        );

        RETURN;
    END;

    INSERT INTO Lecturers (Name, Surname, DepartmentId)
    SELECT Name, Surname, DepartmentId
    FROM inserted;
END;
GO

-- Перевірка роботи тригера
DECLARE @TestDepartmentId INT;
DECLARE @CurrentCount INT;
DECLARE @Counter INT = 1;

SELECT TOP 1 @TestDepartmentId = Id
FROM Departments
ORDER BY Id;

SELECT @CurrentCount = COUNT(*)
FROM Lecturers
WHERE DepartmentId = @TestDepartmentId;

WHILE @CurrentCount < 5
BEGIN
    INSERT INTO Lecturers (Name, Surname, DepartmentId)
    VALUES
    (
        N'TestLimit' + CAST(@Counter AS NVARCHAR(10)),
        N'Trigger',
        @TestDepartmentId
    );

    SET @Counter = @Counter + 1;

    SELECT @CurrentCount = COUNT(*)
    FROM Lecturers
    WHERE DepartmentId = @TestDepartmentId;
END;

BEGIN TRY
    INSERT INTO Lecturers (Name, Surname, DepartmentId)
    VALUES
    (
        N'TestLimitBlocked',
        N'Trigger',
        @TestDepartmentId
    );
END TRY
BEGIN CATCH
    PRINT ERROR_MESSAGE();
END CATCH;

SELECT *
FROM Lecturers
WHERE DepartmentId = @TestDepartmentId;

-- Видалення тестових викладачів
DELETE FROM Lecturers
WHERE Name LIKE N'TestLimit%';
GO
