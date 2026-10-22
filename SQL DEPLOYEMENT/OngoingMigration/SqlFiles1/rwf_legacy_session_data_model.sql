/*
	Webtrans migration: Session data sharing between legacy and new Dot.Net core code
	Version: Initial table
	Date: 01-11-2023	
*/
if not exists(select 1 from sys.objects where lower(name) = 's_legacy_session_data' and upper(type) = 'U')
begin
   create table s_legacy_session_data (
		row_id int primary key clustered identity(1,1),
		legacy_session_id varchar(200),
		legacy_session_data varchar(8000) not null		
   );   
   
	create unique index unique_legacy_session_id on 
		s_legacy_session_data(legacy_session_id);
		
	print 'table s_legacy_session_data created successfully';		
end else 
	print 'table s_legacy_session_data already exists';

go

