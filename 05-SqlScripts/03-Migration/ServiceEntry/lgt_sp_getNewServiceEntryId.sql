
-- 1️⃣ Add config for ServiceEntry ID padding only if not exists
IF NOT EXISTS (SELECT 1 FROM tbl_app_config_var WHERE var_name = 'LGT_SERVICEENTRY_NUM_SCHEME_PADSIZE')
BEGIN
    INSERT INTO tbl_app_config_var 
    (row_id, var_name, datatype, scope, var_type, def_value, datatypes2app_elm, scope2app_elm, var_type2app_elm, remark, createdate, updatedate)
    VALUES 
    (
        (SELECT ISNULL(MAX(row_id),0) + 1 FROM tbl_app_config_var), 
        'LGT_SERVICEENTRY_NUM_SCHEME_PADSIZE', 
        0, 0, 0, 6, 268435604, 268435610, 268435612, 
        'Padding size {FY}{BRANCH_ID}{SERVICEENTRY_COUNTER} for SERVICEENTRY counter in SERVICEENTRY Id', 
        GETDATE(), GETDATE()
    );
END
--delete from tbl_app_config_var where var_name='LGT_SERVICEENTRY_NUM_SCHEME_PADSIZE'
-- 2️⃣ Create ServiceEntry number tracking table only if not exists
IF OBJECT_ID('s_serviceentry_num_scheme', 'U') IS NULL
BEGIN
    CREATE TABLE s_serviceentry_num_scheme
    (
        row_id INT PRIMARY KEY,  
        branch_row_id INT NOT NULL UNIQUE,  -- Branch reference with unique constraint
        serviceentry_counter INT NOT NULL DEFAULT 1
    );
END

-- 3️⃣ Initialize counter for branches only if branch not already present
INSERT INTO s_serviceentry_num_scheme (row_id, branch_row_id, serviceentry_counter)
SELECT 
    ROW_NUMBER() OVER (ORDER BY row_id) AS row_id,
    row_id AS branch_row_id,
    1 AS serviceentry_counter
FROM TBL_BRANCH b
WHERE NOT EXISTS (SELECT 1 FROM s_serviceentry_num_scheme s WHERE s.branch_row_id = b.row_id);



CREATE OR ALTER PROCEDURE lgt_sp_getNewServiceEntryId
(
    @nLoginBranchRowId INT,
    @sFinancialYear VARCHAR(4),
    @sNewServiceEntryId VARCHAR(20) OUTPUT
)
AS
BEGIN
  
 declare @nCounterPadSize int = (select cast(def_value as int) from tbl_app_config_var where var_name = 'LGT_SERVICEENTRY_NUM_SCHEME_PADSIZE');  
 declare @sPadZeros varchar(10) = replicate('0',@nCounterPadSize), @nServiceEntryNewCounter int = 0, @sServiceEntryNewCounter varchar(15) = '', @sBranchId varchar(6) = '';  
   
    -- Get current counter and branch_id
    SELECT 
        @nServiceEntryNewCounter = serviceentry_counter,
        @sBranchId = (SELECT branch_id FROM tbl_branch WHERE row_id = @nLoginBranchRowId)
    FROM s_serviceentry_num_scheme WITH (UPDLOCK)
    WHERE branch_row_id = @nLoginBranchRowId;

    -- Increment counter
    UPDATE s_serviceentry_num_scheme
    SET serviceentry_counter = serviceentry_counter + 1
    WHERE branch_row_id = @nLoginBranchRowId;

    -- Pad and create new ID
    SET @sServiceEntryNewCounter = FORMAT(@nServiceEntryNewCounter, @sPadZeros);
    SET @sNewServiceEntryId = CONCAT(@sFinancialYear, @sBranchId, @sServiceEntryNewCounter);
END;
