/*
	Webtrans migration: All new refined num scheme tables for document id generations. For avoiding locking conflicts
	Version: Initial tables
	Date: 02-Nov-2023, 05-04-2024		
*/
if not exists(select 1 from sys.objects where lower(name) = 's_gdm_num_scheme' and upper(type) = 'U')
begin
   create table s_gdm_num_scheme (
		row_id int primary key clustered identity(1,1),
		branch_row_id int not null,
		gdm_counter int not null
   );
   
   if exists(select 1 from sys.indexes where lower(name) = 'unique_gdm_num_scheme')
   	drop index unique_gdm_num_scheme on s_gdm_num_scheme;
   
	create unique index unique_gdm_num_scheme on 
		s_gdm_num_scheme(branch_row_id);
end;   

go

if not exists(select 1 from sys.objects where lower(name) = 's_lhs_num_scheme' and upper(type) = 'U')
begin
   create table s_lhs_num_scheme (
		row_id int primary key clustered identity(1,1),
		branch_row_id int not null,
		lhs_counter int not null
   );
   
   if exists(select 1 from sys.indexes where lower(name) = 'unique_lhs_num_scheme')
   	drop index unique_lhs_num_scheme on s_gdm_num_scheme;
   
	create unique index unique_lhs_num_scheme on 
		s_lhs_num_scheme(branch_row_id);
end;   

go

