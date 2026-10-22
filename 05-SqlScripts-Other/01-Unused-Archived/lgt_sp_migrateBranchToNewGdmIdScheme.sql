/* 
	Date			: 30-10-2023
	SP Name		: lgt_sp_migrateBranchToNewGdmIdScheme
	Description	: Creates new counter row for branch for which no records is present in num scheme table and writes
	              latest counter value from legacy table 
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_migrateBranchToNewGdmIdScheme' and type = 'P')
begin
   drop procedure lgt_sp_migrateBranchToNewGdmIdScheme;
end

go

create procedure lgt_sp_migrateBranchToNewGdmIdScheme(
	@nLoginBranchRowId int
)	
as
begin try
	declare @nGdmCurrentCounter int = 0, @sErrorMsg varchar(5000) = '';
	
	if not exists (select 1 from s_gdm_num_scheme where branch_row_id = @nLoginBranchRowId) begin
		if exists (
				select 1 from tbl_num_sch
				where des_row_id = @nLoginBranchRowId 
				and rel_nm = 'gdm_from_br2branch'
				and   src_tbl_id = 42
				and   des_tbl_id = 12			
			) begin
			begin transaction;

			select @nGdmCurrentCounter = cntr
			from tbl_num_sch with (updlock) 		
			where des_row_id = @nLoginBranchRowId
			and   rel_nm = 'gdm_from_br2branch'
			and   src_tbl_id = 42
			and   des_tbl_id = 12;

			insert into s_gdm_num_scheme
				(branch_row_id, gdm_counter)
			values
				(@nLoginBranchRowId,@nGdmCurrentCounter);

			commit transaction;
		end;	
	end;
end try
begin catch
	set @sErrorMsg = concat('SQL error in lgt_sp_migrateBranchToNewGdmIdScheme : ', ERROR_MESSAGE());
	if @@trancount > 0 rollback transaction;
	throw 50001, @sErrorMsg, 1;
end catch;

go

/*

exec lgt_sp_migrateBranchToNewGdmIdScheme @nLoginBranchRowId = 268436378
select * from s_gdm_num_scheme;
go

*/

