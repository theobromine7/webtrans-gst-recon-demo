IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_postSavePODEntryEntity') 
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_postSavePODEntryEntity;
END
GO

CREATE PROCEDURE [lgt_sp_postSavePODEntryEntity]  
(  
    @nRowId INT,
    @lIsNewEntry BIT,
    @nLoginBranchRowId INT,
    @sFinancialYear VARCHAR(20),
    @sAddedRowIds VARCHAR(3000),
    @sDeletedRowIds VARCHAR(3000),
    @sJsonEntity VARCHAR(MAX)
)  
AS  
BEGIN  
    SET NOCOUNT ON;  

    DECLARE @sNewPODEntryNo VARCHAR(20) = ''; 

    DECLARE
        @DepartmentRowId INT = NULL, 
        @BranchRowId INT = @nLoginBranchRowId, 
        @State INT = NULL, 
        @TripCategory INT = NULL;

    --------------------------------------------
    -- NUMBER SERIES GENERATION
    --------------------------------------------
    IF @lIsNewEntry = 1 AND ISNULL(@nRowId, 0) > 0
    BEGIN 
        EXEC lgt_sp_generate_doc_SeriesNumber 
            @DepartmentRowId = @DepartmentRowId,
            @BranchRowId = @BranchRowId,
            @State = @State,
            @TripCategory = @TripCategory,
            @ComponentName = 'PODENTRY',
            @GeneratedSeriesNumber = @sNewPODEntryNo OUTPUT;

        UPDATE TBL_DS_HEAD
        SET ds_id = @sNewPODEntryNo 
        WHERE row_id = @nRowId;
    END 

    --------------------------------------------
    -- UPDATE Branch in pod head
    --------------------------------------------
    UPDATE TBL_DS_HEAD
    SET ds_head2branch = @nLoginBranchRowId 
    WHERE row_id = @nRowId;

    --------------------------------------------
    -- UPDATE LR STATUS FROM POD DETAILS
    --------------------------------------------
    UPDATE lr
    SET 
        lr.lr_ops_status2app_elm = det.pod_status2app_elm,
        lr.is_pod_created = 1   -- ADDED HERE
    FROM tbl_lr_head lr
    INNER JOIN TBL_POD_DETAILS det
        ON det.pod_lr2lr_head = lr.row_id
    WHERE det.pod_details2ds_head = @nRowId;

    --------------------------------------------
    -- UPDATE POD UPLOAD FLAG IN LR HEAD
    --------------------------------------------
    UPDATE lr
    SET lr.is_pod_upload = CASE 
                              WHEN EXISTS (
                                  SELECT 1 
                                  FROM TBL_POD_DETAILS det
                                  WHERE det.pod_lr2lr_head = lr.row_id
                                    AND det.pod_details2ds_head = @nRowId
                                    AND ISNULL(det.is_pod_upload, 0) = 1
                              )
                              THEN 1 
                              ELSE 0 
                           END
    FROM tbl_lr_head lr
    WHERE EXISTS (
        SELECT 1 
        FROM TBL_POD_DETAILS det
        WHERE det.pod_lr2lr_head = lr.row_id
          AND det.pod_details2ds_head = @nRowId
    );

    --------------------------------------------
    -- DEBUG (OPTIONAL)
    --------------------------------------------
    PRINT 'Generated POD Entry No: ' + ISNULL(@sNewPODEntryNo, '');
    PRINT 'Row ID: ' + CAST(@nRowId AS VARCHAR);

    --------------------------------------------
    -- FINAL OUTPUT
    --------------------------------------------
    SELECT row_id 
    FROM TBL_DS_HEAD 
    WHERE row_id = @nRowId;

END
GO