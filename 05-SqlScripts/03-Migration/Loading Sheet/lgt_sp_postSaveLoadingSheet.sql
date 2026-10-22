if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveLoadingSheet') and type = 'P')
begin
   drop procedure lgt_sp_postSaveLoadingSheet;
end

go
create procedure [dbo].lgt_sp_postSaveLoadingSheet(  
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
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '',@IsgdmCreate int=0;  
   declare @sNewLhsNo varchar(20) = ''; 
   declare @sAssignee int,
   @sBranchId varchar(10) = '',
 @sRecoveryId varchar(50) = '';
  select @IsgdmCreate = isnull(is_gdm_create,0) from TBL_LOADINGSHEET_HEAD  where row_id=@nRowId
  if(@IsgdmCreate=1)
  begin
THROW 50001,
    'Existing LS Gdm Created,Please Referesh',
    1;  end 
   -- Get BranchId from tbl_branch
   select @sBranchId = branch_id 
   from tbl_branch 
   where row_id = @nLoginBranchRowId;

   if @lIsNewEntry = 1
   begin
       --set @sRecoveryId = 'CR' + @sBranchId + cast(@nRowId as varchar(10));

       --update TBL_CREDIT_RECOVERY_HEAD
       --set recovery_id = @sRecoveryId,recovery_org_br2branch=@nLoginBranchRowId
       --where row_id = @nRowId;
UPDATE TBL_LOADINGSHEET_HEAD
SET ls_no = CONCAT('LS', @nRowId)
WHERE row_id = @nRowId;
	  -- select * from TBL_LOADINGSHEET_HEAD where row_id=@nRowId;
   end;
  UPDATE lh
SET lh.isincludeinls = 1
FROM tbl_lr_head lh
WHERE lh.row_id IN (
    SELECT ld.ls_detail2lr_head
    FROM TBL_LOADINGSHEET_details ld
    WHERE ld.ls_detail2_ls_head = @nRowId
      AND ld.is_exclude = 1
);

UPDATE lh
SET lh.isincludeinls = 0
FROM tbl_lr_head lh
WHERE lh.row_id IN (
    SELECT ld.ls_detail2lr_head
    FROM TBL_LOADINGSHEET_details ld
    WHERE ld.ls_detail2_ls_head = @nRowId
      AND ld.is_exclude = 0
);

  	   select ls_no from TBL_LOADINGSHEET_HEAD where row_id=@nRowId;

   goto Normal_Exit;  
  
Custom_Error_Exit:  
 --  throw 50001, @sCustomErrMsg, 0;  
  
Normal_Exit:  
  
end;  





