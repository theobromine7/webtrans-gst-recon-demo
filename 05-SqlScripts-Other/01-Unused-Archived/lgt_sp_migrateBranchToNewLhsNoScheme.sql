/* 
	Date			: 05-04-2024
	SP Name		: lgt_sp_migrateBranchToNewLhsNoScheme
	Description	: Creates new counter row for branch for which no records is present in num scheme table and writes
	              latest counter value from legacy table 
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_migrateBranchToNewLhsNoScheme' and type = 'P')
begin
   drop procedure lgt_sp_migrateBranchToNewLhsNoScheme;
end

go

create procedure lgt_sp_migrateBranchToNewLhsNoScheme(
	@nLoginBranchRowId int
)	
as
begin try
	declare @nLhsCurrentCounter int = 0, @sErrorMsg varchar(5000) = '';
	
	if not exists (select 1 from s_lhs_num_scheme where branch_row_id = @nLoginBranchRowId) begin
		if exists (
				select 1 from tbl_num_sch
				where des_row_id = @nLoginBranchRowId 
				and rel_nm = 'lhs_org_br2branch'
				and   src_tbl_id = 46
				and   des_tbl_id = 12		
			) begin
			begin transaction;

			select @nLhsCurrentCounter = cntr
			from tbl_num_sch with (updlock) 
			where des_row_id = @nLoginBranchRowId 
			and rel_nm = 'lhs_org_br2branch'
			and   src_tbl_id = 46
			and   des_tbl_id = 12;		

			insert into s_lhs_num_scheme
				(branch_row_id, lhs_counter)
			values
				(@nLoginBranchRowId,@nLhsCurrentCounter);

			commit transaction;
		end;	
	end;
end try
begin catch
	set @sErrorMsg = concat('SQL error in lgt_sp_migrateBranchToNewLhsNoScheme : ', ERROR_MESSAGE());
	if @@trancount > 0 rollback transaction;
	throw 50001, @sErrorMsg, 1;
end catch;

go

/*

exec lgt_sp_migrateBranchToNewLhsNoScheme @nLoginBranchRowId = 268436378
select * from s_lhs_num_scheme;
go

*/

