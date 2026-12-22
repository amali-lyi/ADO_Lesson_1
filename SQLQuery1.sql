use Univercity;
create table Students(
Id int primary key identity not null,
FirstName nvarchar(30) not null check(FirstName!=''),
Surname nvarchar(30) not null check(LEN(LTRIM(RTRIM(Surname)))>0),
Age int check(Age>0 and Age<101) default 18,
Email nvarchar(50) unique check(Email<>''),
DateOfBirth datetime,
GroupId int not null references Groups(Id),
check(Surname<>FirstName)
)

alter table Groups alter column GroupName nvarchar(30) not null;
insert into Students values (N'Вікторія',N'Сушко',41,'vik@gmail.com','1985-05-03',1);
insert into Students(FirstName,Surname,Email,DateOfBirth,GroupId) values (N'Іван',N'Сушко','ivan@gmail.com','1985-05-03',1);
insert into Students values (N'Анатолій',N'Смішко',21,'v@gmail.com','2006-05-01',1),(N'Анна',N'Смішко',20,'an@gmail.com','2007-04-01',1);
select * from Students;
select FirstName, Surname, Email from Students;
select FirstName+' '+Surname as 'ПІ', Email as 'електронна пошта' from Students;
select CONCAT(FirstName,' ',Surname) as 'ПІ', S.Age,Email as 'електронна пошта', G.GroupName from Students S, Groups G
where S.GroupId=G.Id;
select * from Groups;
--delete from Groups where Id=2;
insert into Groups values ('P52'); 
--встановлення ідентифікатора вручну
set IDENTITY_INSERT Groups on;
insert into Groups(Id, GroupName) values (2,'P53'); 
set IDENTITY_INSERT Groups off;

create table Departments(
Id int primary key identity not null,
DepartmentName nvarchar(30) not null check(DepartmentName!=''),
)
insert into Departments values (N'РПЗ'),(N'ГіД'),(N'КБ'); 
select * from Departments;

create table Teachers(
Id int primary key identity not null,
FirstName nvarchar(30) not null check(FirstName!=''),
Surname nvarchar(30) not null check(LEN(LTRIM(RTRIM(Surname)))>0),
Age int check(Age>0 and Age<101) not null,
Email nvarchar(50) unique check(Email<>''),
DateOfBirth datetime,
)
insert into Teachers values (N'Вікторія',N'Сушко',41,'vik@gmail.com','1985-05-03'),(N'Сергій',N'Рубан',46,'r@gmail.com','1980-06-03'),(N'Олександра',N'Рубан',40,'ol@gmail.com','1986-05-03');
select * from Teachers;
create table TeachersOnDepartment(
Id int primary key identity not null,
TeacherId int not null references Teachers(Id), 
DepartmentId int not null references Departments(Id)
)
delete from Teachers;
insert into TeachersOnDepartment values(7,1),(7,2),(8,1),(8,3),(9,3);
--drop table Teachers;
select concat(T.FirstName,' ', T.Surname) as Fullname, D.DepartmentName from Teachers as T, Departments D, TeachersOnDepartment as TD
where T.Id=TD.TeacherId and D.Id=TD.DepartmentId;
