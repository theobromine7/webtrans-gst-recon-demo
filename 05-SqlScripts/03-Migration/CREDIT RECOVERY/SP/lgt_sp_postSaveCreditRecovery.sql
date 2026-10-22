if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveCreditRecovery') and type = 'P')
begin
   drop procedure lgt_sp_postSaveCreditRecovery;
end

go
create procedure [dbo].[lgt_sp_postSaveCreditRecovery](  
   @nRowId int,  
   @lIsNewEntry bit,     
   @nLoginBranchRowId int,    
   @sFinancialYear varchar(4),     
   @sAddedRowIds varchar(3000),    
   @sDeletedRowIds varchar(3000),  
   @sJsonEntity varchar(max)  
  , @lIsNewEntryAdvance bit
)     
as  
begin   
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';  
   declare @sNewLhsNo varchar(20) = ''; 
   declare @sAssignee int,
   @sBranchId varchar(10) = '',
           @sRecoveryId varchar(50) = '';
   select @sAssignee= assignperson2contact  from TBL_CREDIT_RECOVERY_HEAD where row_id=@nRowId

   -- Get BranchId from tbl_branch
   select @sBranchId = branch_id 
   from tbl_branch 
   where row_id = @nLoginBranchRowId;

   if @lIsNewEntry = 1
   begin
       set @sRecoveryId = 'CR' + @sBranchId + cast(@nRowId as varchar(10));

       update TBL_CREDIT_RECOVERY_HEAD
       set recovery_id = @sRecoveryId,recovery_org_br2branch=@nLoginBranchRowId
       where row_id = @nRowId;
   end;
   --exec [dbo].[lgt_sp_GetNewDocNo]  @DocType='LHS',   @DocTypeId =268435577 ,@SrcTblId = 46,
   --@IsAutoNum_FinYearwise =0 ,@DocDate = '2024-12-17',@nBusDept=null,@DOCNO=@sNewLhsNo output
  
 --  if @lIsNewEntry = 1
 --  begin
 -- --update tbl_lhs_head set lhs_no=@sNewLhsNo
 -- --  where row_id =   @nRowId
 -- select * from TBL_CREDIT_RECOVERY_HEAD where row_id=@nRowId
	--end;
 -- select lhs_no from tbl_lhs_head where row_id =   @nRowId  
     	UPDATE TBL_CHALLEN_HEAD_SALES SET assigne2contact = @sAssignee WHERE row_id IN (select Val from [dbo].[fn_String_To_Table] (@sAddedRowIds,',',0));
     	UPDATE TBL_CHALLEN_HEAD_SALES SET assigne2contact = null WHERE row_id IN (select Val from [dbo].[fn_String_To_Table] (@sDeletedRowIds,',',0));
		--select assigne2contact,* from TBL_CHALLEN_HEAD_SALES where challen_id='CS08495347'
   goto Normal_Exit;  
  
Custom_Error_Exit:  
 --  throw 50001, @sCustomErrMsg, 0;  
  
Normal_Exit:  
  
end;  
