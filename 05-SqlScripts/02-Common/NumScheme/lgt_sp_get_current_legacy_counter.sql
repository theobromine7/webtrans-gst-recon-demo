/* 
	Date			: 14-05-2026
	SP Name		: lgt_sp_get_current_legacy_counter
	Description	: Get legacy counter from tbl_num_sch table so counter now migrates to 's_num_scheme_counter'
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_get_current_legacy_counter' and type = 'P')
begin
   drop procedure lgt_sp_get_current_legacy_counter;
end

go

create procedure lgt_sp_get_current_legacy_counter(
	@sDocType varchar(50),
	@nLinkedEntityType int,
	@nLinkedRowId int,
	@nSrcTblId int,
	@nDesTblId int,
	@nDocCounter int output
)	
as
begin
	set @nDocCounter = isnull((select cntr from tbl_num_sch where src_tbl_id = @nSrcTblId and des_tbl_id = @nDesTblId and des_row_id = @nLinkedRowId),1);
end;

go

/*
	declare @nDocCounter int = 0;
	exec lgt_sp_get_current_legacy_counter 
		@sDocType = 'poc',
		@nLinkedEntityType = 3,
		@nLinkedRowId = 555, 
		@nSrcTblId = -1,
		@nDesTblId = -1,		
		@nDocCounter = @nDocCounter output;

	select @nDocCounter as DocCounter;
	go
*/

