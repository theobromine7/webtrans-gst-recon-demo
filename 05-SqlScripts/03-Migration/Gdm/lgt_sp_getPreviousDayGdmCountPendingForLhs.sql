if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getPreviousDayGdmCountPendingForLhs' and type = 'P')
begin
   drop procedure lgt_sp_getPreviousDayGdmCountPendingForLhs;
end

go
-- exec lgt_sp_getPreviousDayGdmCountPendingForLhs 268436378
--create procedure lgt_sp_getPreviousDayGdmCountPendingForLhs
--	@nLoginBranch int
--as
--begin
--	select count(1) as gdm_count from TBL_GDM_HEAD a 
--					left join TBL_LHS_DET b on a.row_id = b.lhs_gdm2gdm_head
--					where 
--					a.create_date > '2025/05/01' and
--					cast(a.create_date as date) < cast(getdate() as date) and
--					 b.lhs_gdm2gdm_head is null  and
--					 a.gdm_create2branch = @nLoginBranch 
--end
create PROCEDURE [dbo].[lgt_sp_getPreviousDayGdmCountPendingForLhs]        
 @nLoginBranch INT       
AS      
BEGIN 
DECLARE @IsApplyCondition INT=0;
SELECT @IsApplyCondition = ISNULL(def_value, 0)
FROM TBL_APP_CONFIG_VAR
WHERE var_name = 'GdmlockpendingForLHS';
--select  @IsApplyCondition


    SELECT COUNT(1) AS gdm_count
    FROM TBL_GDM_HEAD a       
    LEFT JOIN TBL_LHS_DET b ON a.row_id = b.lhs_gdm2gdm_head      
    WHERE       
        a.create_date > '2025-05-25' 
        AND DATEDIFF(DAY, a.create_date, GETDATE()) > 3 
        AND CAST(a.create_date AS DATE) < CAST(GETDATE() AS DATE) 
        AND b.lhs_gdm2gdm_head IS NULL  
        AND a.gdm_create2branch = @nLoginBranch    
		and @IsApplyCondition=1;
END

