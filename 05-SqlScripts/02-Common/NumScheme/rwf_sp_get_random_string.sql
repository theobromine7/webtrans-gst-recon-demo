/* 
	Date			: 13-05-2026
	SP Name		: rwf_sp_get_random_string
	Description	: Returns random string with passed size and prefix
*/
if exists(select 1 from sys.objects where lower(name) = 'rwf_sp_get_random_string' and type = 'P')
begin
   drop procedure rwf_sp_get_random_string;
end

go

create procedure rwf_sp_get_random_string(
	@sPrefix varchar(6),
	@nSize int,
	@sRandomStr varchar(50) output
) 
as
begin
	set @sRandomStr = concat(@sPrefix, substring(cast(abs(cast(crypt_gen_random(50) as bigint)) as varchar), 1, @nSize)); 
end;

go

/*
	declare @sRandomString varchar(50) = '';
	exec rwf_sp_get_random_string @sPrefix = 'dmy-', @nSize = 11, @sRandomStr = @sRandomString output;

	select @sRandomString as RandomString;
	
	go
*/

