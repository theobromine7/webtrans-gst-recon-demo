

IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_postsave_selectedrecord') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_postsave_selectedrecord;
END
GO

CREATE PROCEDURE [dbo].[lgt_sp_postsave_selectedrecord]
(
    @nVehicleRowid  VARCHAR(MAX) = '',
    @nInventoryRowid VARCHAR(MAX) = '',  
    @nCategoryRowid  VARCHAR(MAX) = '',  
    @nLoginBranch    VARCHAR(MAX) = '',
    @nLoginUser      VARCHAR(MAX) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @VehicleTypeRowId INT = dbo.rwf_fn_getAppListElmRowId('LIST_ITEM', 'VEHICLE');

    DECLARE @nRowId INT;
    SELECT @nRowId = NEXT VALUE FOR seq_ISSUE_HEAD;

    INSERT INTO TBL_ISSUE_HEAD (row_id, assigneeType, assignee, issue_2branch, CreatedBy, issue_dt)
    VALUES (@nRowId, @VehicleTypeRowId, @nVehicleRowid, @nLoginBranch, @nLoginUser, GETDATE());

    
    INSERT INTO TBL_ISSUE_DETAIL (row_id, issue_det2issue_head, issue_det2item_master, iissue_det2category_head)
    SELECT
        NEXT VALUE FOR seq_ISSUE_DETAIL,
        @nRowId,
        TRY_CAST(s.value AS INT),
        TRY_CAST(@nCategoryRowid AS INT)
    FROM STRING_SPLIT(@nInventoryRowid, ',') s
    WHERE TRY_CAST(s.value AS INT) IS NOT NULL;

	exec lgt_sp_postSaveAssetAllocation 
    @nRowId = @nRowId,
    @lIsNewEntry = 1,
    @nLoginBranchRowId = @nLoginBranch,
    @sFinancialYear = '2026',   
    @sAddedRowIds = '', 
    @sDeletedRowIds = '',
    @sJsonEntity ='';
    

END
GO