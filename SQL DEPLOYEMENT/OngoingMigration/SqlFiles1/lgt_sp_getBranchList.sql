IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getBranchList') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getBranchList;
END;
GO 
 
-- Example Execution: EXEC lgt_sp_getBranchList '%Central%'
Create PROCEDURE lgt_sp_getBranchList      
	@sUmbrellaSearchText VARCHAR(60) = '%'

	AS      
BEGIN 

SELECT 
    brch.row_id,
    ISNULL(brch.branch_name, '') AS BranchName,
    ISNULL(brch.branch_id, '') AS BranchId,
    ISNULL(app.[name], '') AS [Type]
	, brch.createdate AS CreateDate

FROM 
    TBL_BRANCH brch
    LEFT JOIN TBL_APP_LIST_ELM app WITH (NOLOCK) 
        ON app.row_id = brch.branch_type2app_elm
    LEFT JOIN TBL_ADDRESS addr WITH (NOLOCK) 
        ON addr.row_id = brch.br_primary_add2address
 
-- Add filtering logic here
WHERE
    brch.branch_name LIKE @sUmbrellaSearchText OR
    brch.branch_id LIKE @sUmbrellaSearchText

	order by brch.createdate

END;
GO