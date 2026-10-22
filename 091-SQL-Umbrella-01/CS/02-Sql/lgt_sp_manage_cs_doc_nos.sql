/* 
	Date			: 12-05-2026
	SP Name		: lgt_sp_manage_cs_doc_nos
	Description	: migrate all doc nos for CS from random/dummy to actual doc nos
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_manage_cs_doc_nos' and type = 'P')
begin
   drop procedure lgt_sp_manage_cs_doc_nos;
end

go

create procedure lgt_sp_manage_cs_doc_nos(
	@nEntityRowId int
)	
as
begin
	select 'ok';
end;

go

/*
	exec lgt_sp_manage_cs_doc_nos  @nEntityRowId = 0;
*/

