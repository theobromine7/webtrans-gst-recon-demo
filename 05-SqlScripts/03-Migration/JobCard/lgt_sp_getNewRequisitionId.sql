



-- 1️⃣ Add config for JobCard ID padding only if not exists
IF NOT EXISTS (SELECT 1 FROM tbl_app_config_var WHERE var_name = 'LGT_REQUISITION_NUM_SCHEME_PADSIZE')
BEGIN
    INSERT INTO tbl_app_config_var 
    (row_id, var_name, datatype, scope, var_type, def_value, datatypes2app_elm, scope2app_elm, var_type2app_elm, remark, createdate, updatedate)
    VALUES 
    (
        (SELECT ISNULL(MAX(row_id),0) + 1 FROM tbl_app_config_var), 
        'LGT_REQUISITION_NUM_SCHEME_PADSIZE', 
        0, 0, 0, 6, 268435604, 268435610, 268435612, 
        'Padding size {FY}{BRANCH_ID}{REQUISITION_COUNTER} for REQUISITION counter in REQUISITION Id', 
        GETDATE(), GETDATE()
    );
END
--delete from tbl_app_config_var where var_name='LGT_JOBCARD_NUM_SCHEME_PADSIZE'
-- 2️⃣ Create JobCard number tracking table only if not exists
IF OBJECT_ID('s_requisition_num_scheme', 'U') IS NULL
BEGIN
    CREATE TABLE s_requisition_num_scheme
    (
        row_id INT PRIMARY KEY,  
        branch_row_id INT NOT NULL UNIQUE,  -- Branch reference with unique constraint
        requisition_counter INT NOT NULL DEFAULT 1
    );
END

-- 3️⃣ Initialize counter for branches only if branch not already present
--INSERT INTO s_requisition_num_scheme (row_id, branch_row_id, requisition_counter)
--SELECT 
--    ROW_NUMBER() OVER (ORDER BY row_id) AS row_id,
--    row_id AS branch_row_id,
--    1 AS requisition_counter
--FROM TBL_BRANCH b
--WHERE NOT EXISTS (SELECT 1 FROM s_requisition_num_scheme s WHERE s.branch_row_id = b.row_id);

INSERT INTO s_requisition_num_scheme (row_id, branch_row_id, requisition_counter)
SELECT 
    ROW_NUMBER() OVER (ORDER BY b.row_id) 
    + ISNULL((SELECT MAX(row_id) FROM s_requisition_num_scheme), 0) AS row_id,
    b.row_id AS branch_row_id,
    1 AS requisition_counter
FROM TBL_BRANCH b
WHERE NOT EXISTS (
    SELECT 1 
    FROM s_requisition_num_scheme s 
    WHERE s.branch_row_id = b.row_id
);

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getNewRequisitionId') and type = 'P') 
begin
 drop procedure lgt_sp_getNewRequisitionId;
end
go
CREATE PROCEDURE lgt_sp_getNewRequisitionId
(
    @nLoginBranchRowId INT,
    @sFinancialYear VARCHAR(4),
    @sNewRequisitionId VARCHAR(20) OUTPUT
)
AS
BEGIN
  
 declare @nCounterPadSize int = (select cast(def_value as int) from tbl_app_config_var where var_name = 'LGT_REQUISITION_NUM_SCHEME_PADSIZE');  
 declare @sPadZeros varchar(10) = replicate('0',@nCounterPadSize), @nRequisitionNewCounter int = 0, @sRequisitionNewCounter varchar(15) = '', @sBranchId varchar(6) = '';  
   
    -- Get current counter and branch_id
    SELECT 
        @nRequisitionNewCounter = requisition_counter,
        @sBranchId = (SELECT branch_id FROM tbl_branch WHERE row_id = @nLoginBranchRowId)
    FROM s_requisition_num_scheme WITH (UPDLOCK)
    WHERE branch_row_id = @nLoginBranchRowId;

    -- Increment counter
    UPDATE s_requisition_num_scheme
    SET requisition_counter = requisition_counter + 1
    WHERE branch_row_id = @nLoginBranchRowId;

    -- Pad and create new ID
    SET @sRequisitionNewCounter = FORMAT(@nRequisitionNewCounter, @sPadZeros);
    SET @sNewRequisitionId = CONCAT(@sFinancialYear, @sBranchId, @sRequisitionNewCounter);
END;
