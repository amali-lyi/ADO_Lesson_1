USE Academy;
GO

-- 1. представлення з повною інформацією про студентів

CREATE OR ALTER VIEW dbo.vw_StudentsFullInfo
AS
SELECT
    s.Id,
    s.FirstName,
    s.Surname,
    g.GroupName,
    d.DepartmentName,
    f.Name AS FacultyName
FROM Students s
INNER JOIN Groups g ON s.GroupId = g.Id
INNER JOIN Departments d ON g.DepartmentId = d.Id
INNER JOIN Faculties f ON d.FacultyId = f.Id;
GO

SELECT * FROM dbo.vw_StudentsFullInfo;
GO


-- 2. кількість студентів у кожній групі

CREATE OR ALTER VIEW dbo.vw_StudentsCountByGroup
AS
SELECT
    g.GroupName,
    g.Year,
    COUNT(s.Id) AS StudentsCount
FROM Groups g
LEFT JOIN Students s ON g.Id = s.GroupId
GROUP BY g.GroupName, g.Year;
GO

SELECT * FROM dbo.vw_StudentsCountByGroup;
GO


-- 3. список викладачів із кафедрою та факультетом

CREATE OR ALTER VIEW dbo.vw_TeachersFullInfo
AS
SELECT
    t.Id,
    t.FirstName,
    t.Surname,
    d.DepartmentName,
    f.Name AS FacultyName
FROM Teachers t
INNER JOIN TeachersOnDepartment td ON t.Id = td.TeacherId
INNER JOIN Departments d ON td.DepartmentId = d.Id
INNER JOIN Faculties f ON d.FacultyId = f.Id;
GO

SELECT * FROM dbo.vw_TeachersFullInfo;
GO


-- 4. оновлюване представлення для таблиці Students

CREATE OR ALTER VIEW dbo.vw_StudentsEdit
AS
SELECT
    FirstName AS Name,
    Surname,
    GroupId
FROM Students;
GO

-- додавання запису
INSERT INTO dbo.vw_StudentsEdit (Name, Surname, GroupId)
VALUES ('Test', 'Student', 1);

SELECT * FROM dbo.vw_StudentsEdit;
GO

-- оновлення запису
UPDATE dbo.vw_StudentsEdit
SET Name = 'Updated'
WHERE Surname = 'Student';

SELECT * FROM dbo.vw_StudentsEdit;
GO

-- видалення запису
DELETE FROM dbo.vw_StudentsEdit
WHERE Surname = 'Student';

SELECT * FROM dbo.vw_StudentsEdit;
GO


-- 5. кількість кафедр на кожному факультеті

CREATE OR ALTER VIEW dbo.vw_DepartmentsCountByFaculty
AS
SELECT
    f.Name AS FacultyName,
    COUNT(d.Id) AS DepartmentsCount
FROM Faculties f
LEFT JOIN Departments d ON f.Id = d.FacultyId
GROUP BY f.Name;
GO

SELECT * FROM dbo.vw_DepartmentsCountByFaculty;
GO


-- 6. процедура отримання інформації про всіх студентів

CREATE OR ALTER PROCEDURE dbo.usp_GetAllStudents
AS
BEGIN
    SELECT
        s.FirstName,
        s.Surname,
        g.GroupName,
        f.Name AS FacultyName
    FROM Students s
    INNER JOIN Groups g ON s.GroupId = g.Id
    INNER JOIN Departments d ON g.DepartmentId = d.Id
    INNER JOIN Faculties f ON d.FacultyId = f.Id;
END;
GO

EXEC dbo.usp_GetAllStudents;
GO


-- 7. процедура отримання інформації про всіх викладачів

CREATE OR ALTER PROCEDURE dbo.usp_GetAllTeachers
AS
BEGIN
    SELECT
        t.FirstName,
        t.Surname,
        d.DepartmentName,
        f.Name AS FacultyName
    FROM Teachers t
    INNER JOIN TeachersOnDepartment td ON t.Id = td.TeacherId
    INNER JOIN Departments d ON td.DepartmentId = d.Id
    INNER JOIN Faculties f ON d.FacultyId = f.Id;
END;
GO

EXEC dbo.usp_GetAllTeachers;
GO


-- 8. повна інформація про всі групи

CREATE OR ALTER PROCEDURE dbo.usp_GetAllGroups
AS
BEGIN
    SELECT
        g.GroupName,
        g.Year,
        d.DepartmentName,
        f.Name AS FacultyName,
        COUNT(s.Id) AS StudentsCount
    FROM Groups g
    INNER JOIN Departments d ON g.DepartmentId = d.Id
    INNER JOIN Faculties f ON d.FacultyId = f.Id
    LEFT JOIN Students s ON g.Id = s.GroupId
    GROUP BY
        g.GroupName,
        g.Year,
        d.DepartmentName,
        f.Name;
END;
GO

EXEC dbo.usp_GetAllGroups;
GO


-- 9. студенти конкретної групи

CREATE OR ALTER PROCEDURE dbo.usp_GetStudentsByGroup
    @GroupName NVARCHAR(100)
AS
BEGIN
    SELECT
        s.Id,
        s.FirstName,
        s.Surname,
        g.GroupName
    FROM Students s
    INNER JOIN Groups g ON s.GroupId = g.Id
    WHERE g.GroupName = @GroupName;
END;
GO

-- приклад виконання
EXEC dbo.usp_GetStudentsByGroup @GroupName = N'П53';
GO


-- 10. студенти конкретного факультету

CREATE OR ALTER PROCEDURE dbo.usp_GetStudentsByFaculty
    @FacultyName NVARCHAR(100)
AS
BEGIN
    SELECT
        s.Id,
        s.FirstName,
        s.Surname,
        g.GroupName,
        f.Name AS FacultyName
    FROM Students s
    INNER JOIN Groups g ON s.GroupId = g.Id
    INNER JOIN Departments d ON g.DepartmentId = d.Id
    INNER JOIN Faculties f ON d.FacultyId = f.Id
    WHERE f.Name = @FacultyName;
END;
GO

-- приклад виконання
EXEC dbo.usp_GetStudentsByFaculty @FacultyName = N'Компьютерный факультет';
GO


-- 11. студенти за діапазоном курсів

CREATE OR ALTER PROCEDURE dbo.usp_GetStudentsByYear
    @StartYear INT,
    @EndYear INT
AS
BEGIN
    SELECT
        s.Id,
        s.FirstName,
        s.Surname,
        g.GroupName,
        g.Year
    FROM Students s
    INNER JOIN Groups g ON s.GroupId = g.Id
    WHERE g.Year BETWEEN @StartYear AND @EndYear;
END;
GO

-- приклад виконання
EXEC dbo.usp_GetStudentsByYear
    @StartYear = 1,
    @EndYear = 3;
GO


-- 12. додавання нового студента з використанням OUTPUT

CREATE OR ALTER PROCEDURE dbo.usp_AddStudent
    @FirstName NVARCHAR(100),
    @Surname NVARCHAR(100),
    @GroupId INT = 1,
    @NewStudentId INT OUTPUT
AS
BEGIN
    INSERT INTO Students (FirstName, Surname, GroupId)
    VALUES (@FirstName, @Surname, @GroupId);

    SET @NewStudentId = SCOPE_IDENTITY();
END;
GO

-- приклад виконання
DECLARE @StudentId INT;

EXEC dbo.usp_AddStudent
    @FirstName = N'Test',
    @Surname = N'User',
    @GroupId = 1,
    @NewStudentId = @StudentId OUTPUT;

SELECT @StudentId AS NewStudentId;
GO


-- 13. середня кількість студентів на факультеті через RETURN

CREATE OR ALTER PROCEDURE dbo.usp_GetAverageStudents
    @FacultyName NVARCHAR(100)
AS
BEGIN
    DECLARE @Average INT;

    SELECT @Average = CAST(AVG(CAST(StudentCount AS DECIMAL(10,2))) AS INT)
    FROM
    (
        SELECT
            g.Id,
            COUNT(s.Id) AS StudentCount
        FROM Groups g
        INNER JOIN Departments d ON g.DepartmentId = d.Id
        INNER JOIN Faculties f ON d.FacultyId = f.Id
        LEFT JOIN Students s ON g.Id = s.GroupId
        WHERE f.Name = @FacultyName
        GROUP BY g.Id
    ) AS GroupCounts;

    RETURN ISNULL(@Average, 0);
END;
GO

-- приклад виконання
DECLARE @AverageStudents INT;

EXEC @AverageStudents = dbo.usp_GetAverageStudents
    @FacultyName = N'Компьютерный факультет';

SELECT @AverageStudents AS AverageStudents;
GO


-- 14. мінімальна та максимальна кількість студентів у групах

CREATE OR ALTER PROCEDURE dbo.usp_GetMinMaxStudents
    @MinStudents INT OUTPUT,
    @MaxStudents INT OUTPUT
AS
BEGIN
    SELECT
        @MinStudents = MIN(StudentCount),
        @MaxStudents = MAX(StudentCount)
    FROM
    (
        SELECT
            g.Id,
            COUNT(s.Id) AS StudentCount
        FROM Groups g
        LEFT JOIN Students s ON g.Id = s.GroupId
        GROUP BY g.Id
    ) AS GroupCounts;
END;
GO

-- приклад виконання
DECLARE @MinCount INT;
DECLARE @MaxCount INT;

EXEC dbo.usp_GetMinMaxStudents
    @MinStudents = @MinCount OUTPUT,
    @MaxStudents = @MaxCount OUTPUT;

SELECT
    @MinCount AS MinStudents,
    @MaxCount AS MaxStudents;
GO


-- резервне копіювання та відновлення

USE master;
GO

-- встановлення повної моделі відновлення

ALTER DATABASE Academy
SET RECOVERY FULL;
GO

-- створення повної резервної копії

BACKUP DATABASE Academy
TO DISK = 'C:\SQLBackups\Academy_Full.bak'
WITH INIT, FORMAT, NAME = 'Academy Full Backup';
GO

-- створення резервної копії журналу транзакцій

BACKUP LOG Academy
TO DISK = 'C:\SQLBackups\Academy_Log.trn'
WITH INIT, NAME = 'Academy Log Backup';
GO

-- відновлення з повної резервної копії

ALTER DATABASE Academy
SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO

RESTORE DATABASE Academy
FROM DISK = 'C:\SQLBackups\Academy_Full.bak'
WITH REPLACE, NORECOVERY;
GO

-- відновлення з резервної копії журналу транзакцій

RESTORE LOG Academy
FROM DISK = 'C:\SQLBackups\Academy_Log.trn'
WITH RECOVERY;
GO

-- повернення звичайного режиму доступу

ALTER DATABASE Academy
SET MULTI_USER;
GO