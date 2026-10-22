-- lgt_sp_getUserCred  'RCPL'  
Alter procedure lgt_sp_getUserCred(                                  
 @nUserId nvarchar(500) = null                                
)                                  
as                                  
begin try     
declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';      
select * 
from TBL_USER 
where login_id = @nUserId;  

    DECLARE @nLoginUserId Int;  
    Select @nLoginUserId = row_id from TBL_USER where login_id = @nUserId; 

	  DECLARE @nUserBranchRowId Int;
    Select @nUserBranchRowId = row_id 
    from TBL_BRANCH 
    where branch_name = 'BKG FURSUNGI';

	DECLARE @nRepBranchId Int;
    Select @nRepBranchId = rep_branch2branch 
    from TBL_BRANCH 
    Where row_id = @nUserBranchRowId;

	-- 2. Branches  
    Select   
        br.row_id As Code,   
        br.branch_name As Text  
    from TBL_BRANCH br  
    Where 
        br.rep_branch2branch = @nRepBranchId 

end try                                  
begin catch                                   
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;             
end catch;   
  
  
  
  
  
  