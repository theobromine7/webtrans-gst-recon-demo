USE [WEBTRANS_BATCO]
GO
/****** Object:  StoredProcedure [dbo].[lgt_sp_GetUnparkedLHSCount]    Script Date: 09/10/2025 6:15:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_GetUnparkedLHSCount' and type = 'P')
begin
   drop procedure lgt_sp_GetUnparkedLHSCount;
end

go

 --to update on live from uat    
 --select * from tbl_branch where branch_name like 'nas%'

 --alter table tbl_branch add branchTypeChangedEff_date datetime
 --update tbl_branch set branchTypeChangedEff_date ='06/01/2025' where row_id = 100001566

--  lgt_sp_GetUnparkedLHSCount 268436378      
create PROCEDURE [dbo].[lgt_sp_GetUnparkedLHSCount] --  536872821   
 @BranchId INT--  declare @BranchId INT  =536872821    
AS      
BEGIN      
    SET NOCOUNT ON;      
 declare @IsApplycndtn int=0;      
 select @IsApplycndtn= def_value from TBL_APP_CONFIG_VAR where var_name='lgt_getunparkedLHS_tolockCS'      
 declare @IsHO_BRANCH int = dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','HO_BRANCH');      
 declare @IsGODOWN_ONLY int = dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','GODOWN_ONLY');      
 declare @IsLOCATION int = dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','LOCATION');      
  declare @lockdate as date ='01/26/2025'

 declare @BranchnottoconsiderbeforeDate as datetime = ((select branchTypeChangedEff_date
 from tbl_Branch where row_id = @BranchId))
  if @BranchnottoconsiderbeforeDate is not null begin 
	set @lockdate = @BranchnottoconsiderbeforeDate end
   
   SELECT isnull(COUNT(*),0) AS UnparkedLHSCount       
     from tbl_gdm_head gdm 
	inner join tbl_branch br on br.row_id=gdm.gdm_to_br2branch-- lhs.lhs_curr_br2branch  
	inner   join TBL_APP_LIST_ELm elm on elm.row_id = branch_type2app_elm
    
    WHERE    exists (select lhs_gdm2gdm_head from tbl_lhs_det ld where
	ld.lhs_gdm2gdm_head= gdm.row_id  group by lhs_gdm2gdm_head)and
        -- Not parked (LHS not linked in tbl_lar_head)      
        gdm.row_id NOT IN (      
            SELECT lar.lar_gdm2gdm      
            FROM tbl_lar_head lar      
            WHERE lar.lar_gdm2gdm IS NOT NULL      
     group by lar.lar_gdm2gdm   )      
        -- Older than 10 days      
        AND DATEDIFF(DAY, gdm.create_date, GETDATE()) > 10      
        -- Matches passed branch ID      
  and convert(date,gdm.create_date) >=@lockdate  

        AND br.row_id = @BranchId      
  and br.branch_type2app_elm in(@IsHO_BRANCH,@IsGODOWN_ONLY,@IsLOCATION)      
  and @IsApplycndtn=1;      
END 