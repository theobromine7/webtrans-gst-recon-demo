if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveFuelEntity') and type = 'P')
begin
   drop procedure lgt_sp_postSaveFuelEntity;
end

go

Create procedure [dbo].[lgt_sp_postSaveFuelEntity](    
   @nRowId int,    
   @lIsNewEntry bit,       
   @nLoginBranchRowId int,  
   @nLoginAccount INT,
    @nLoginUser INT,
    @LoginDeptID INT,
    @finYearID INT,
   @sFinancialYear varchar(4),       
   @sAddedRowIds varchar(3000),      
   @sDeletedRowIds varchar(3000),    
   @sJsonEntity varchar(max)    
)       
as    
begin     
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';    
   declare @sNewLhsNo varchar(20) = '';      
    
    
  select row_id from tbl_fuel_details where row_id = @nRowId;  
       declare @triprowid int;
	     select @triprowid= trip_id2trip_head from tbl_fuel_details where row_id = @nRowId;  


	   	-- fuel trip  posting
    EXEC lgt_sp_posting_fuel_exp_tripclosing
        @nRowId = @triprowid,
        @nLoginBranch = @nLoginBranchRowId,
        @nLoginAccount = @nLoginAccount,
        @nLoginUser = @nLoginUser,
        @LoginDeptID = @LoginDeptID,
        @finYearID = @finYearID;
   goto Normal_Exit;    
    
Custom_Error_Exit:    
   throw 50001, @sCustomErrMsg, 0;    
    
Normal_Exit:    
    
end;  
 
  
  
  
               

