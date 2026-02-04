create database EmployeeManagementDB;
go

use EmployeeManagementDB;

create table Users (
    UserID int identity(1,1) primary key,
    Username nvarchar(100) not null unique,
    PasswordHash nvarchar(256) not null,
    IsActive bit default 1
);

select * from Users;

create table Departments (
    DepartmentID int identity(1,1) primary key,
    DepartmentName nvarchar(100) not null
);

select * from Departments;

create table Employees (
    EmployeeID int identity(1,1) primary key,
    FullName nvarchar(100),
    Email nvarchar(100),
    Phone nvarchar(20),
    Gender nvarchar(10),
    DOB date,
    DepartmentID int,
    Skills nvarchar(500),
    Designation nvarchar(100),
    ProfileImagePath nvarchar(255),
    IsDeleted bit default 0,

    constraint FK_Department foreign key (DepartmentID) references Departments(DepartmentID)
);

select * from Employees;

delete from Employees where EmployeeID = 6;

create or alter procedure InsertUser
    @Username nvarchar(100),
    @PasswordHash nvarchar(256)
as
begin
    insert into Users (Username, PasswordHash)
    values (@Username, @PasswordHash);
end

create procedure ValidateUserLogin
    @Username nvarchar(100),
    @PasswordHash nvarchar(256)
as
begin
    select UserID, Username
    from Users
    where Username = @Username and PasswordHash = @PasswordHash and IsActive = 1;
end

create procedure InsertEmployee
    @FullName nvarchar(100),
    @Email nvarchar(100),
    @Phone nvarchar(20),
    @Gender nvarchar(10),
    @DOB date,
    @DepartmentID int,
    @Skills nvarchar(500),
    @Designation nvarchar(100),
    @ProfileImagePath nvarchar(255)
as
begin
    insert into Employees (FullName, Email, Phone, Gender, DOB, DepartmentID, Skills, Designation, ProfileImagePath)
    values (@FullName, @Email, @Phone, @Gender, @DOB, @DepartmentID, @Skills, @Designation, @ProfileImagePath);
end

create procedure UpdateEmployee
    @EmployeeID int,
    @FullName nvarchar(100),
    @Email nvarchar(100),
    @Phone nvarchar(20),
    @Gender nvarchar(10),
    @DOB date,
    @DepartmentID int,
    @Skills nvarchar(500),
    @Designation nvarchar(100),
    @ProfileImagePath nvarchar(255)
as
begin
    update Employees
    set FullName = @FullName,
        Email = @Email,
        Phone = @Phone,
        Gender = @Gender,
        DOB = @DOB,
        DepartmentID = @DepartmentID,
        Skills = @Skills,
        Designation = @Designation,
        ProfileImagePath = @ProfileImagePath
    where EmployeeID = @EmployeeID;
end

create or alter procedure GetEmployeeByID
    @EmployeeID int
as
begin
    select 
        E.EmployeeID,
        E.FullName,
        E.Email,
        E.Phone,
        E.Gender,
        E.DOB,
        E.Designation,
        D.DepartmentName,
        E.ProfileImagePath
    from Employees E
    left join Departments D on E.DepartmentID = D.DepartmentID
    where E.EmployeeID = @EmployeeID and E.IsDeleted = 0;
end

create or alter procedure GetAllEmployees
as
begin
    select 
        E.EmployeeID, 
        E.FullName, 
        E.Email, 
        E.Phone, 
        E.ProfileImagePath, 
        E.Designation, 
        D.DepartmentID,
        D.DepartmentName
    from Employees E
    inner join Departments D on E.DepartmentID = D.DepartmentID
    where E.IsDeleted = 0;
end

create or alter procedure SoftDeleteEmployee (@EmployeeID int)
as
begin
    update Employees set IsDeleted = 1 where EmployeeID = @EmployeeID;
end

create or alter procedure GetFilteredEmployees
    @DepartmentName nvarchar(100) = null,
    @Search nvarchar(100) = null
as
begin
    select E.EmployeeID, E.FullName, E.Email, E.Phone, D.DepartmentName, E.Designation
    from Employees E
    inner join Departments D on E.DepartmentID = D.DepartmentID
    where E.IsDeleted = 0
        and (@DepartmentName is null or D.DepartmentName = @DepartmentName)
        and (
            @Search is null or
            E.FullName like '%' + @Search + '%' or
            E.Email like '%' + @Search + '%' or
            E.Phone like '%' + @Search + '%'
        )
    order by E.FullName;
end

create table EmployeeAudit (
    AuditID int identity(1,1) primary key,
    EmployeeID int,
    DeletedBy varchar(100) default system_user,
    DeletedAt datetime default getdate()
);
go

select * from EmployeeAudit;

create or alter trigger trg_LogEmployeeDeletion
on Employees
after delete
as
begin
    set nocount on;

    declare @DeletedBy nvarchar(100) = cast(session_context(n'DeletedBy') as nvarchar(100));

    insert into EmployeeAudit (EmployeeID, DeletedBy, DeletedAt)
    select EmployeeID, isnull(@DeletedBy, system_user), getdate()
    from deleted;
end
