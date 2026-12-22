use Academy;
--1. Групи (Groups)
create table Groups(
Id int primary key identity not null,
Name nvarchar(10) not null unique check(Name!=''),
Rating int not null check(Rating >= 0 and Rating <= 5),
Year int not null check (Year >= 1 and Year <= 5)
);
--2. Кафедри (Departments)
create table Departments(
Id int primary key identity not null,
Financing money not null default 0 check(Financing >= 0), 
Name nvarchar(100) not null unique check(Name!=''),
);
--3. Факультети (Faculties)
create table Faculties(
Id int primary key identity not null,
Name nvarchar(100) not null unique check(Name!=''),
);
--4. Викладачі (Teachers)
create table Teachers(
Id int primary key identity not null,
EmploymentDate date not null check(EmploymentDate>=1990-01-01),
Name nvarchar(max) not null check(Name!=''),
Surname nvarchar(max) not null check(Surname!=''),
Premium money not null default 0 check(Premium>=0),
Salary money not null check(Salary>0),
);