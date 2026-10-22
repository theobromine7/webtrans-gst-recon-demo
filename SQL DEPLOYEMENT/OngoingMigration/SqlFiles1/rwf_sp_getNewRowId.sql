/* 
	Date			: 21-08-2023
	SP Name		: rwf_sp_getNewRowId
	Description	: Rafai web framework ORM row id generation SP, can be used across all code patterns in new 
	LogisticUI/new webtrans by pure CS, Rafai EF, MS EF or pure SQL scripts
*/
if exists(select 1 from sys.objects where lower(name) = 'rwf_sp_getNewRowId' and type = 'P')
begin
   drop procedure rwf_sp_getNewRowId;
end   

go

create procedure rwf_sp_getNewRowId(@sSeqObjectName varchar(500), @nNewRowId int output)
as
begin
	declare @sSqlQry nvarchar(500) = '', @sRowIdParam nvarchar(100) = '@nNewRowId int output';

	set @sSqlQry = replace('set @nNewRowId = (next value for {0});','{0}', @sSeqObjectName);
	exec sp_executesql @sSqlQry, @sRowIdParam, @nNewRowId = @nNewRowId output;
end;

go 

