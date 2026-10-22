/* 
	Date			: 26-06-2024
	SP Name		: rwf_sp_getDbLibRowIdNoCommit
	Description	: Get DB Library based row id without commit so can be used in our ACID SQL flow as below:
		{auto generated ORM umbrealla SQL [Manual SQL]} in [Manual SQL] code where 
			[Manual SQL] => [Post Save SP => Extn SP flow] construct
*/
if exists(select 1 from sys.objects where lower(name) = 'rwf_sp_getDbLibRowIdNoCommit' and type = 'P')
begin
   drop procedure rwf_sp_getDbLibRowIdNoCommit;
end

go

create procedure rwf_sp_getDbLibRowIdNoCommit(
	@sObjectName varchar(100),
	@nNewRowId int out
)	
as
begin
	declare @nObjectDbLibTypeId int = (select tbl_id from tbl_nms where name = @sObjectName);

	select @nNewRowId = offset from tbl_rowids with (updlock) where tbl_id = @nObjectDbLibTypeId;
	if (@@rowcount > 0) begin
      update tbl_rowids set offset = offset + 1 where tbl_id = @nObjectDbLibTypeId;
      select @nNewRowId = power(2,28) + isnull(@nNewRowId,1);
	end; 
end;

go

/*
	Usage:
		declare @nMyNewRowId int = 0;
		exec rwf_sp_getDbLibRowIdNoCommit @sObjectName = 'own_vehicle_inv_det', @nNewRowId = @nMyNewRowId out;
		select @nMyNewRowId as MyNewRowId;
*/
