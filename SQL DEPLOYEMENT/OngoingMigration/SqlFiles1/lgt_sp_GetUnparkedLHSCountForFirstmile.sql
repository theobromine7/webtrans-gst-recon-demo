

if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_GetUnparkedLHSCountForFirstmile' and type = 'P')
begin
   drop procedure lgt_sp_GetUnparkedLHSCountForFirstmile;
end

go
--  lgt_sp_GetUnparkedLHSCount 268436378
CREATE PROCEDURE lgt_sp_GetUnparkedLHSCountForFirstmile
    @BranchId INT
AS
BEGIN
    SET NOCOUNT ON;
	declare @IsApplycndtn int=0;
	select @IsApplycndtn= def_value from TBL_APP_CONFIG_VAR where var_name='lgt_getunparkedLHS_tolockCS'
	declare @IsHO_BRANCH int = dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','HO_BRANCH');
	declare @IsGODOWN_ONLY int = dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','GODOWN_ONLY');
	declare @IsLOCATION int = dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','LOCATION');

   SELECT isnull(COUNT(*),0) AS UnparkedLHSCount
    FROM tbl_lhs_head lhs
	left join tbl_branch br on br.row_id=lhs.lhs_curr_br2branch
    WHERE 
        -- Not parked (LHS not linked in tbl_lar_head)
        lhs.row_id NOT IN (
            SELECT lar.lar_lhs2lhs_head
            FROM tbl_lar_head lar
            WHERE lar.lar_lhs2lhs_head IS NOT NULL
        )
        -- Older than 10 days
        AND DATEDIFF(DAY, lhs.create_dt, GETDATE()) > 10
        -- Matches passed branch ID
        AND lhs.lhs_curr_br2branch = @BranchId
		and br.branch_type2app_elm in(@IsHO_BRANCH,@IsGODOWN_ONLY,@IsLOCATION)
		and @IsApplycndtn=1;
END
