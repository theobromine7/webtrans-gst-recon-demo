



-- 1️⃣ Add config for WorkOrder ID padding only if not exists
IF NOT EXISTS (SELECT 1 FROM tbl_app_config_var WHERE var_name = 'LGT_WORKORDER_NUM_SCHEME_PADSIZE')
BEGIN
    INSERT INTO tbl_app_config_var 
    (row_id, var_name, datatype, scope, var_type, def_value, datatypes2app_elm, scope2app_elm, var_type2app_elm, remark, createdate, updatedate)
    VALUES 
    (
        (SELECT ISNULL(MAX(row_id),0) + 1 FROM tbl_app_config_var),
        'LGT_WORKORDER_NUM_SCHEME_PADSIZE',
        0, 0, 0, 6,
        268435604, 268435610, 268435612,
        'Padding size {FY}{BRANCH_ID}{WORKORDER_COUNTER} for WORKORDER counter in WORKORDER Id',
        GETDATE(), GETDATE()
    );
END
-- 2️⃣ Create WorkOrder number tracking table only if not exists
IF OBJECT_ID('s_workorder_num_scheme', 'U') IS NULL
BEGIN
    CREATE TABLE s_workorder_num_scheme
    (
        row_id INT PRIMARY KEY,
        branch_row_id INT NOT NULL UNIQUE,
        workorder_counter INT NOT NULL DEFAULT 1
    );
END

-- 3️⃣ Initialize counter for branches only if branch not already present
INSERT INTO s_workorder_num_scheme (row_id, branch_row_id, workorder_counter)
SELECT 
    ROW_NUMBER() OVER (ORDER BY row_id) AS row_id,
    row_id AS branch_row_id,
    1 AS workorder_counter
FROM TBL_BRANCH b
WHERE NOT EXISTS (SELECT 1 FROM s_workorder_num_scheme s WHERE s.branch_row_id = b.row_id);


  IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getNewWorkorderId') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getNewWorkorderId;
END
GO
create procedure lgt_sp_getNewWorkorderId(  
 @nLoginBranchRowId int,  
 @sFinancialYear varchar(4),  
 @sNewWorkorderId varchar(15) output  
)   
as  
begin  
 declare @nCounterPadSize int = (select cast(def_value as int) from tbl_app_config_var where var_name = 'LGT_WORKORDER_NUM_SCHEME_PADSIZE');  
 declare @sPadZeros varchar(10) = replicate('0',@nCounterPadSize), @nWorkorderNewCounter int = 0, @sWorkorderNewCounter varchar(15) = '', @sBranchId varchar(6) = '';  
   
 select @nWorkorderNewCounter = workorder_counter,   
  @sBranchId = (select branch_id from tbl_branch where row_id = @nLoginBranchRowId)  
 from s_workorder_num_scheme with (updlock, index(unique_workorder_num_scheme))  
 where branch_row_id = @nLoginBranchRowId;  
  
 update s_workorder_num_scheme   
 set workorder_counter = workorder_counter + 1   
 where branch_row_id = @nLoginBranchRowId;  
  
 set @sWorkorderNewCounter = format(@nWorkorderNewCounter, @sPadZeros);    
 set @sNewWorkorderId = concat(@sFinancialYear, @sBranchId, @sWorkorderNewCounter);   
end;  