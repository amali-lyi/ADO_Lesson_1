    END AS TriggerType
FROM sys.triggers T
WHERE T.parent_class = 1;
GO

-- Задачі на користувацькі функції

-- Завдання 1. Кількість студентів у групі
CREATE OR ALTER FUNCTION dbo.GetStudentsCount
(
    @GroupId INT
)
RETURNS INT
AS
BEGIN
    DECLARE @StudentCount INT;

    SELECT @StudentCount = COUNT(*)
    FROM Students
    WHERE GroupId = @GroupId;

    RETURN @StudentCount;
END;
GO

SELECT dbo.GetStudentsCount(1) AS StudentCount;
SELECT dbo.GetStudentsCount(3) AS StudentCount;
SELECT dbo.GetStudentsCount(5) AS StudentCount;
GO

-- Завдання 2. Групи з невеликою кількістю студентів
CREATE OR ALTER FUNCTION dbo.GetSmallGroups
(
    @MaxStudents INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        G.Id,
        G.GroupName,
        COUNT(S.Id) AS StudentCount
    FROM Groups G
    LEFT JOIN Students S ON S.GroupId = G.Id
    GROUP BY G.Id, G.GroupName
    HAVING COUNT(S.Id) <= @MaxStudents
);
GO

SELECT *
FROM dbo.GetSmallGroups(3);
GO

-- Завдання 3. Середня кількість студентів у групах факультету
CREATE OR ALTER FUNCTION dbo.GetAverageStudentsByFaculty
(
    @FacultyName NVARCHAR(100)
)
RETURNS FLOAT
AS
BEGIN
    DECLARE @Average FLOAT;

    SELECT @Average = AVG(CAST(StudentCount AS FLOAT))
    FROM
    (
        SELECT COUNT(S.Id) AS StudentCount
        FROM Faculties F
        JOIN Departments D ON D.FacultyId = F.Id
        JOIN Groups G ON G.DepartmentId = D.Id
        LEFT JOIN Students S ON S.GroupId = G.Id
        WHERE F.Name = @FacultyName
        GROUP BY G.Id
    ) AS GroupCounts;

    RETURN @Average;
END;
GO

SELECT
    Name AS FacultyName,
    dbo.GetAverageStudentsByFaculty(Name) AS AverageStudents
FROM Faculties;
GO

-- Завдання 4. Інформація про студентів за роком навчання
CREATE OR ALTER FUNCTION dbo.GetStudentsByYear
(
    @Year INT
)
RETURNS @Students TABLE
(
    StudentId INT,
    FirstName NVARCHAR(100),
    Surname NVARCHAR(100),
    GroupName NVARCHAR(100),
    Year INT
)
AS
BEGIN
    INSERT INTO @Students
    SELECT
        S.Id,
        S.FirstName,
        S.Surname,
        G.GroupName,
        G.Year
    FROM Students S
    JOIN Groups G ON G.Id = S.GroupId
    WHERE G.Year = @Year;

    RETURN;
END;
GO

SELECT *
FROM dbo.GetStudentsByYear(1);
GO
