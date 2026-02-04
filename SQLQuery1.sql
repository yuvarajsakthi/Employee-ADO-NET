CREATE DATABASE EmployeeManagementDB;
GO

USE EmployeeManagementDB;

CREATE TABLE Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    Username NVARCHAR(100) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(256) NOT NULL,
    IsActive BIT DEFAULT 1
);

SELECT * FROM Users;

CREATE TABLE Departments (
    DepartmentID INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentName NVARCHAR(100) NOT NULL
);

SELECT * FROM Departments;

CREATE TABLE Employees (
    EmployeeID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100),
    Email NVARCHAR(100),
    Phone NVARCHAR(20),
    Gender NVARCHAR(10),
    DOB DATE,
    DepartmentID INT,
    Skills NVARCHAR(500),
    Designation NVARCHAR(100),
    ProfileImagePath NVARCHAR(255),
    IsDeleted BIT DEFAULT 0,

    CONSTRAINT FK_Department FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

SELECT * FROM Employees;

DELETE FROM Employees WHERE EmployeeID = 6;

CREATE OR ALTER PROCEDURE InsertUser
    @Username NVARCHAR(100),
    @PasswordHash NVARCHAR(256)
AS
BEGIN
    INSERT INTO Users (Username, PasswordHash)
    VALUES (@Username, @PasswordHash);
END

CREATE PROCEDURE ValidateUserLogin
    @Username NVARCHAR(100),
    @PasswordHash NVARCHAR(256)
AS
BEGIN
    SELECT UserID, Username
    FROM Users
    WHERE Username = @Username AND PasswordHash = @PasswordHash AND IsActive = 1;
END

CREATE PROCEDURE InsertEmployee
    @FullName NVARCHAR(100),
    @Email NVARCHAR(100),
    @Phone NVARCHAR(20),
    @Gender NVARCHAR(10),
    @DOB DATE,
    @DepartmentID INT,
    @Skills NVARCHAR(500),
    @Designation NVARCHAR(100),
    @ProfileImagePath NVARCHAR(255)
AS
BEGIN
    INSERT INTO Employees (FullName, Email, Phone, Gender, DOB, DepartmentID, Skills, Designation, ProfileImagePath)
    VALUES (@FullName, @Email, @Phone, @Gender, @DOB, @DepartmentID, @Skills, @Designation, @ProfileImagePath);
END

CREATE PROCEDURE UpdateEmployee
    @EmployeeID INT,
    @FullName NVARCHAR(100),
    @Email NVARCHAR(100),
    @Phone NVARCHAR(20),
    @Gender NVARCHAR(10),
    @DOB DATE,
    @DepartmentID INT,
    @Skills NVARCHAR(500),
    @Designation NVARCHAR(100),
    @ProfileImagePath NVARCHAR(255)
AS
BEGIN
    UPDATE Employees
    SET FullName = @FullName,
        Email = @Email,
        Phone = @Phone,
        Gender = @Gender,
        DOB = @DOB,
        DepartmentID = @DepartmentID,
        Skills = @Skills,
        Designation = @Designation,
        ProfileImagePath = @ProfileImagePath
    WHERE EmployeeID = @EmployeeID;
END


CREATE OR ALTER PROCEDURE GetEmployeeByID
    @EmployeeID INT
AS
BEGIN
SELECT E.EmployeeID, E.FullName, E.Email, E.Phone, E.Gender, E.DOB,
           D.DepartmentName, E.Skills, E.Designation, E.ProfileImagePath
    FROM Employees E
    INNER JOIN Departments D ON E.DepartmentID = D.DepartmentID
    WHERE E.IsDeleted = 0 AND EmployeeID = @EmployeeID;
END

CREATE OR ALTER PROCEDURE GetEmployeeByID
    @EmployeeID INT
AS
BEGIN
    SELECT 
        E.EmployeeID,
        E.FullName,
        E.Email,
        E.Phone,
        E.Gender,
        E.DOB,
        E.Designation,
        D.DepartmentName,
        E.ProfileImagePath
    FROM Employees E
    LEFT JOIN Departments D ON E.DepartmentID = D.DepartmentID
    WHERE E.EmployeeID = @EmployeeID AND E.IsDeleted = 0
END


-- Fetch all employees with department
CREATE OR ALTER PROCEDURE GetAllEmployees AS
BEGIN
    SELECT E.EmployeeID, E.FullName, E.Email, E.Phone, E.Gender, E.DOB,
           E.Designation, E.ProfileImagePath, D.DepartmentName
    FROM Employees E
    LEFT JOIN Departments D ON E.DepartmentID = D.DepartmentID
    WHERE E.IsDeleted = 0
END

-- Fetch details for one
CREATE OR ALTER PROCEDURE GetEmployeeByID (@EmployeeID INT) AS
BEGIN
    SELECT E.EmployeeID, E.FullName, E.Email, E.Phone, E.Gender, E.DOB,
           E.Designation, E.Skills, E.ProfileImagePath, D.DepartmentName
    FROM Employees E
    LEFT JOIN Departments D ON E.DepartmentID = D.DepartmentID
    WHERE E.EmployeeID = @EmployeeID AND E.IsDeleted = 0
END

-- Soft delete employee
CREATE OR ALTER PROCEDURE SoftDeleteEmployee (@EmployeeID INT) AS
BEGIN
    UPDATE Employees SET IsDeleted = 1 WHERE EmployeeID = @EmployeeID
END


CREATE OR ALTER PROCEDURE GetFilteredEmployees
    @DepartmentName NVARCHAR(100) = NULL,
    @Search NVARCHAR(100) = NULL
AS
BEGIN
    SELECT e.EmployeeID, e.FullName, e.Email, e.Phone, d.DepartmentName, e.Designation
    FROM Employees e
    INNER JOIN Departments d ON e.DepartmentID = d.DepartmentID
    WHERE e.IsDeleted = 0
        AND (@DepartmentName IS NULL OR d.DepartmentName = @DepartmentName)
        AND (
            @Search IS NULL OR
            e.FullName LIKE '%' + @Search + '%' OR
            e.Email LIKE '%' + @Search + '%' OR
            e.Phone LIKE '%' + @Search + '%'
        )
    ORDER BY e.FullName
END


-- GetAllEmployees (Updated)
CREATE OR ALTER PROCEDURE GetAllEmployees
AS
BEGIN
    SELECT 
        E.EmployeeID, 
        E.FullName, 
        E.Email, 
        E.Phone, 
        E.ProfileImagePath, 
        E.Designation, 
        D.DepartmentID,
        D.DepartmentName
    FROM Employees E
    INNER JOIN Departments D ON E.DepartmentID = D.DepartmentID
    WHERE E.IsDeleted = 0
END




-- Create the audit table
CREATE TABLE EmployeeAudit (
    AuditID      INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeID   INT,
    DeletedBy    VARCHAR(100) DEFAULT SYSTEM_USER,
    DeletedAt    DATETIME DEFAULT GETDATE()
);
GO

SELECT * FROM EmployeeAudit;

-- Trigger to log deletes
/* CREATE OR ALTER TRIGGER trg_AuditEmployeeDeletion
ON Employees
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO EmployeeAudit (EmployeeID, DeletedBy, DeletedAt)
    SELECT d.EmployeeID, SYSTEM_USER, GETDATE()
    FROM DELETED d;
END 
*/

CREATE OR ALTER TRIGGER trg_LogEmployeeDeletion
ON Employees
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @DeletedBy NVARCHAR(100) = CAST(SESSION_CONTEXT(N'DeletedBy') AS NVARCHAR(100));

    INSERT INTO EmployeeAudit (EmployeeID, DeletedBy, DeletedAt)
    SELECT EmployeeID, ISNULL(@DeletedBy, SYSTEM_USER), GETDATE()
    FROM DELETED;
END

