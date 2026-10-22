IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getNewExpenseId') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getNewExpenseId;
END
GO
CREATE  PROCEDURE lgt_sp_getNewExpenseId  
(  
    @nLoginBranchRowId INT,  
    @sFinancialYear VARCHAR(4),  
    @sNewExpenseId VARCHAR(20) OUTPUT  
)  
AS  
BEGIN  
    
   declare @nCounterPadSize int = (select cast(def_value as int) from tbl_app_config_var where var_name = 'LGT_EXPENSE_NUM_SCHEME_PADSIZE');    
 declare @sPadZeros varchar(10) = replicate('0',@nCounterPadSize), @nExpenseNewCounter int = 0, @sExpenseNewCounter varchar(15) = '', @sBranchId varchar(6) = '';    
     
    -- Get current counter and branch_id  
  SELECT   
    @nExpenseNewCounter = expense_counter,  
    @sBranchId = (SELECT branch_id FROM tbl_branch WHERE row_id = @nLoginBranchRowId)  
FROM s_expense_num_scheme WITH (UPDLOCK)  
WHERE branch_row_id = @nLoginBranchRowId;
  
    -- Increment counter  
    UPDATE s_expense_num_scheme  
    SET expense_counter = expense_counter + 1  
    WHERE branch_row_id = @nLoginBranchRowId;  
  
    -- Pad and generate new ExpenseId  
    SET @sExpenseNewCounter = FORMAT(@nExpenseNewCounter, @sPadZeros);  
    SET @sNewExpenseId = CONCAT(@sFinancialYear, @sBranchId, @sExpenseNewCounter);  
END;