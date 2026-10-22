 if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_postSaveFleetLhsEntity' and type = 'P')
begin
   drop procedure lgt_sp_postSaveFleetLhsEntity;
end

go

create procedure [dbo].[lgt_sp_postSaveFleetLhsEntity](
   @nFleetLhsHeadRowId int,
   @lIsNewLhsEntry bit,
	@nFleetGdmHeadRowId int,   
	@nFleetLrHeadRowId int,   
   @nLoginBranchRowId int,  
   @sFinancialYear varchar(4),   
   @sFleetLhsJsonEntity varchar(max)
)   
as
begin 
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';
   declare @sNewLhsNo varchar(20) = '', @sNewGdmId varchar(20) = '',
		@nLhsHeadExists int = (select count(*) from tbl_lhs_head where row_id = @nFleetLhsHeadRowId);  
   
   if (@nLhsHeadExists < 1) begin
      set @sCustomErrMsg = replace('Fleet Lhs entity with row id ''{0}'' does not exists post save process aborted','{0}',cast(@nFleetLhsHeadRowId as varchar));
      goto Custom_Error_Exit;
   end;   

	/*
   exec lgt_sp_extended_postSaveFleetLhsEntity 
      @nLhsHeadRowId = @nLhsHeadRowId,
      @lIsNewLhsEntry = @lIsNewLhsEntry ,   
      @nLoginBranchRowId = @nLoginBranchRowId,  
      @sFinancialYear = @sFinancialYear,   
      @sLhsJsonEntity = @sLhsJsonEntity;
   */
   if (@lIsNewLhsEntry > 0) begin
      exec lgt_sp_getNewLhsNo 
         @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear,
         @sNewLhsNo = @sNewLhsNo output;         
      update tbl_lhs_head set lhs_no = @sNewLhsNo,lhs_final_br2branch=@nLoginBranchRowId, lhs_chrg_tmp2charg_tmpl = 1 where row_id = @nFleetLhsHeadRowId;
		
		exec lgt_sp_getNewGdmId @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear, @sNewGdmId = @sNewGdmId output;
		update tbl_gdm_head set gdm_id = @sNewGdmId where row_id = @nFleetGdmHeadRowId;	

		-- LR id also need to be replaced from random value to actual value before commit	
   end;      
   
   goto Normal_Exit;

Custom_Error_Exit:
   throw 50001, @sCustomErrMsg, 0;

Normal_Exit:

end;

go
--select lhs_final_br2branch,* from tbl_lhs_head where row_id='268678554'

--select gdm_to_br2branch,* from TBL_GDM_HEAD where gdm_head2fleet_lhs_head=268678554
 --select * from tbl_branch where row_id =268436986

 --select * from TBL_APP_LIST_ELM where name='FTL_FLEET_TO_BRANCH_CODE'