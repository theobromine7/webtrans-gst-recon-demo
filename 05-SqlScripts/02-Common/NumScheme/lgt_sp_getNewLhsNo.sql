/* 
	Date			: 05-04-2024
	SP Name		: lgt_sp_getNewLhsNo
	Description	: Use generate new LHS No before saving new LHS document, transaction should be in calling SP 
	              so if save failed counter is NOT lost
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getNewLhsNo' and type = 'P')
begin
   drop procedure lgt_sp_getNewLhsNo;
end

go

create procedure lgt_sp_getNewLhsNo(
	@nLoginBranchRowId int,
	@sFinancialYear varchar(4),
	@sNewLhsNo varchar(15) output
)	
as
begin
	declare @nCounterPadSize int = (select cast(def_value as int) from tbl_app_config_var where var_name = 'LGT_LHS_NUM_SCHEME_PADSIZE');
	declare @sPadZeros varchar(10) = replicate('0',@nCounterPadSize), @nLhsNewCounter int = 0, @sLhsNewCounter varchar(15) = '', @sBranchId varchar(6) = '';
	

	 IF NOT EXISTS
        (
            SELECT 1
            FROM s_lhs_num_scheme WITH (UPDLOCK, HOLDLOCK)
            WHERE branch_row_id = @nLoginBranchRowId
        )
        BEGIN
            INSERT INTO s_lhs_num_scheme
            (
              
                branch_row_id,
                lhs_counter
            )
            VALUES
            (
             
                @nLoginBranchRowId,
                1
            );

            
        END
	select @nLhsNewCounter = lhs_counter, 
		@sBranchId = (select branch_id from tbl_branch where row_id = @nLoginBranchRowId)
	from s_lhs_num_scheme with (updlock, index(unique_lhs_num_scheme))
	where branch_row_id = @nLoginBranchRowId;

	update s_lhs_num_scheme 
	set lhs_counter = lhs_counter + 1 
	where branch_row_id = @nLoginBranchRowId;

	set @sLhsNewCounter = format(@nLhsNewCounter, @sPadZeros);		
	set @sNewLhsNo = concat(@sFinancialYear, @sBranchId, @sLhsNewCounter); 
end;

go

/*
	declare @sNewLhsNo varchar(15) = '';
	exec lgt_sp_getNewLhsNo 
		@nLoginBranchRowId = 268436055, @sFinancialYear = '23',
		@sNewLhsNo = @sNewLhsNo output

	select @sNewLhsNo as NewLhsNo;

	go
*/

