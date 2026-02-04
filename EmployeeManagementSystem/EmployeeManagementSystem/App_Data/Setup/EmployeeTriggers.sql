-- Create audit table
CREATE TABLE EmployeeAudit (
    AuditID      INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeID   INT,
    DeletedBy    VARCHAR(100) DEFAULT SYSTEM_USER,
    DeletedAt    DATETIME DEFAULT GETDATE()
);
GO

-- Trigger to log soft deletes
CREATE OR ALTER TRIGGER trg_Employee_Delete
ON Employees
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(IsDeleted)
    BEGIN
        INSERT INTO EmployeeAudit (EmployeeID)
        SELECT EmployeeID
        FROM deleted
        WHERE IsDeleted = 1;
    END
END;
GO
