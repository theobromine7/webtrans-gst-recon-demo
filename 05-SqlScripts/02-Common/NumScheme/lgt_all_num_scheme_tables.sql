/*
	Webtrans migration: All new refined num scheme tables for document id generations. For avoiding locking conflicts
	Version: Initial tables
	Date: 02-Nov-2023, 05-04-2024, 28-04-2026		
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
	
	print 'table s_gdm_num_scheme and indexes are created in DB';	
end else 
   print 'table s_gdm_num_scheme already exists in DB';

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
		
	print 'table s_lhs_num_scheme and indexes are created in DB';		
end else 
   print 'table s_lhs_num_scheme already exists in DB';

go

/* New (num) tables for common serial no generations */

if not exists(select 1 from sys.objects where lower(name) = 's_num_scheme_head' and upper(type) = 'U')
begin
   create table s_num_scheme_head (
		row_id int primary key clustered identity(1,1),
		doc_type varchar(50) not null,
		linked_entity_type int not null,
		total_length int not null,
		pad_size int not null,
		prefix varchar(6) null,
		doc_template varchar(200) not null,
		src_tbl_id int not null,
		des_tbl_id int not null,
		consuming_table_column varchar(80),  -- e.g. 'tbl_ds_head.ds_id'
		create_date datetime2 not null,
		modify_date datetime2 not null		
   );
   
   if exists(select 1 from sys.indexes where lower(name) = 'unique_num_scheme_head')
   	drop index unique_num_scheme_head on s_num_scheme_head;
   
	create unique index unique_num_scheme_head on 
		s_num_scheme_head(doc_type);
		
	print 'table s_num_scheme_head and indexes are created in DB';			
end else 
   print 'table s_num_scheme_head already exists in DB';   

go

if not exists(select 1 from sys.objects where lower(name) = 's_num_scheme_counter' and upper(type) = 'U')
begin
   create table s_num_scheme_counter (
		row_id int primary key clustered identity(1,1),
		num_scheme_head2counter int not null,
		linked_row_id int not null,
		counter int not null default 1,
		create_date datetime2 not null,
		last_consumed_date datetime2 not null	
   );
   
   if exists(select 1 from sys.indexes where lower(name) = 'unique_num_scheme_counter')
   	drop index unique_num_scheme_counter on s_num_scheme_counter;
   
	create unique index unique_num_scheme_counter on 
		s_num_scheme_counter(num_scheme_head2counter,linked_row_id);
	
	print 'table s_num_scheme_counter and indexes are created in DB';				
end else 
   print 'table s_num_scheme_counter already exists in DB';    

go

