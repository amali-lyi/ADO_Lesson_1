alter login Vik with name=Amalia;
alter login Amalia with password='12345'
use Univercity
select * from Students
select user_name();
select name from sys.database_principals where name='Vik'
create login AmaliaLysikova with password='qwert';
use Univercity;
select * from Teachers;
create user AmaliaLysikovaManager for login AmaliaLysikova
--alter user AmaliaLysikova with name=AmaliaLysikovaManager
alter role db_owner add member AmaliaLysikovaManager
--alter role db_owner drop member AmaliaLysikovaManager
select name, type_desc from sys.database_principals where sid=suser_sid('AmaliaLysikova') 
create table Users(
Id int identity not null primary key,
Name nvarchar(100) not null unique
)
insert into Users values('Amalia'),('Ann')
select * from Users;
select * from sys.database_principals
exec sp_addsrvrolemember 'AmaliaLysikova', 'sysadmin'
exec sp_dropsrvrolemember 'AmaliaLysikova', 'sysadmin'
use master;
create login Olga with password='1111' must_change, 
check_expiration=on,
default_database=Univercity
select * from sys.sql_logins
alter login Olga with default_database=master
use Univercity;
create user OlgaManager for login Olga
alter role db_datareader add member OlgaManager
select * from Users
drop table Users
select user_name();
drop user OlgaManager
create role [db_manager]
alter role db_manager add member AmaliaLysikovaManager
grant execute on OBJECT::sp_StudentInfo to db_manager
with grant option
exec sp_StudentInfo
select * from sys.database_role_members

grant create table to AmaliaLysikovaManager
alter role db_manager drop member AmaliaLysikovaManager
drop role db_manager
exec sp_helprotect @username='AmaliaLysikovaManager'
grant connect to guest
revoke connect to guest
revoke select on dbo.Teachers from AmaliaLysikovaManager
deny select on dbo.Teachers to AmaliaLysikovaManager
grant select on dbo.Teachers to AmaliaLysikovaManager
exec sp_helprotect 'Teachers'
drop user AmaliaLysikovaManager
select SESSION_ID from sys.dm_exec_sessions where login_name='AmaliaLysikova'
kill 58;

drop login AmaliaLysikova
drop login Olga
drop login Amalia