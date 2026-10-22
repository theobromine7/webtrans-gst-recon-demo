  --exec lgt_sp_postSavePODEntryEntity 
  --                      @nRowId = 500003360,
  --                      @lIsNewEntry = 0,
  --                      @nLoginBranchRowId = 268436349,
  --                      @sFinancialYear = '27',
  --                      @sAddedRowIds = '',
  --                      @sDeletedRowIds = '806055659',
  --                      @sJsonEntity = '{"PodEntryHead":{"RowId":500003360,"DsId":"PODENT0052600010",
		--				"DsDate":"2026-04-29T10:33:00","DsRef":"","DsHeadTobranch":{"Code":"268436349","Text":"PUNE CITY"},
		--				"DsHeadToBusAcc":{"Code":"-1","Text":""},"DsHeadToBusdept":{"Code":"-1","Text":""},
		--				"DsEntryToAppElm":{"Code":"-1","Text":""},"DsHeadToChallanHead":{"Code":"-1","Text":null},
		--				"DataState":{"DBAction":2,"Valid":true,"Filtered":false}},"PodEntryDetail":[{"RowId":500003375,
		--				"ParentRowId":500003360,"PODLink":null,"PODlrTolrHead":{"Code":"806055820","Text":"25F2400267"},
		--				"PODStatus":{"Code":"268435477","Text":"Delivered"},"ArrivalDate":null,"DelDate":null,
		--				"Sender":{"Code":"-1","Text":""},"Receiver":{"Code":"-1","Text":""},"IsAcknoldged":false,
		--				"AcknoldgedDate":null,"PodDate":null,"IsClean":false,"User":{"Code":"-1","Text":""},
		--				"Reason":{"Code":"-1","Text":""},"Remarks":"","IsPODUpload":false,
		--				"DataState":{"DBAction":2,"Valid":true,"Filtered":false}},{"RowId":500003377,"ParentRowId":500003360,"PODLink":null,"PODlrTolrHead":{"Code":"806055659","Text":"25F2400264"},"PODStatus":{"Code":"268435477","Text":"Delivered"},"ArrivalDate":null,"DelDate":null,"Sender":{"Code":"-1","Text":""},"Receiver":{"Code":"-1","Text":""},"IsAcknoldged":false,"AcknoldgedDate":null,"PodDate":null,"IsClean":false,"User":{"Code":"-1","Text":""},"Reason":{"Code":"-1","Text":""},"Remarks":"","IsPODUpload":false,"DataState":{"DBAction":3,"Valid":true,"Filtered":false}}]}'

IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE name = 'lgt_sp_postSavePODEntryEntity' 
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

    --------------------------------------------
    -- VALIDATION
    --------------------------------------------
    IF ISNULL(@nRowId, 0) = 0
    BEGIN
        RAISERROR('Invalid RowId', 16, 1);
        RETURN;
    END

    DECLARE @sNewPODEntryNo VARCHAR(20) = NULL;

    DECLARE
        @DepartmentRowId INT = NULL, 
        @BranchRowId INT = @nLoginBranchRowId, 
        @State INT = NULL, 
        @TripCategory INT = NULL;

    BEGIN TRY
        BEGIN TRAN;

        --------------------------------------------
        -- NUMBER SERIES GENERATION (ONLY NEW ENTRY)
        --------------------------------------------
        IF @lIsNewEntry = 1
        BEGIN 
            EXEC lgt_sp_generate_doc_SeriesNumber 
                @DepartmentRowId = @DepartmentRowId,
                @BranchRowId = @BranchRowId,
                @State = @State,
                @TripCategory = @TripCategory,
                @ComponentName = 'PODENTRY',
                @GeneratedSeriesNumber = @sNewPODEntryNo OUTPUT;
        END 

        --------------------------------------------
        -- UPDATE DS HEAD (COMBINED UPDATE)
        --------------------------------------------
        UPDATE TBL_DS_HEAD
        SET 
            ds_id = CASE 
                        WHEN @lIsNewEntry = 1 THEN @sNewPODEntryNo 
                        ELSE ds_id 
                    END,
            ds_head2branch = @nLoginBranchRowId
        WHERE row_id = @nRowId;

        --------------------------------------------
        -- UPDATE CURRENT BRANCH IN LR (ONLY NEW ENTRY)
        --------------------------------------------
        IF @lIsNewEntry = 1
        BEGIN
            UPDATE lr
            SET lr.pod_current_branch = @nLoginBranchRowId
            FROM tbl_lr_head lr
            INNER JOIN TBL_POD_DETAILS d    
                ON d.pod_lr2lr_head = lr.row_id
            WHERE d.pod_details2ds_head = @nRowId;
        END

        --------------------------------------------
        -- UPDATE LR STATUS + POD CREATED FLAG  select lr_ops_status2app_elm from tbl_lr_head where lr_id='25F2400264'
        --------------------------------------------
        UPDATE lr
        SET 
            lr.lr_ops_status2app_elm = det.pod_status2app_elm,
            lr.is_pod_created = 1
        FROM tbl_lr_head lr
        INNER JOIN TBL_POD_DETAILS det
            ON det.pod_lr2lr_head = lr.row_id
        WHERE det.pod_details2ds_head = @nRowId;

        --------------------------------------------
        -- OPTIMIZED POD UPLOAD FLAG UPDATE
        --------------------------------------------
        UPDATE lr
        SET lr.is_pod_upload = det.is_pod_upload
        FROM tbl_lr_head lr
        INNER JOIN (
            SELECT 
                pod_lr2lr_head, 
               -- MAX(ISNULL(is_pod_upload, 0)) AS is_pod_upload
			   CAST(MAX(CAST(ISNULL(is_pod_upload, 0) AS INT)) AS BIT) AS is_pod_upload
            FROM TBL_POD_DETAILS
            WHERE pod_details2ds_head = @nRowId
            GROUP BY pod_lr2lr_head
        ) det 
            ON det.pod_lr2lr_head = lr.row_id;

			
        --------------------------------------------
        -- RESET DELETED LR FLAGS FIRST
        --------------------------------------------
        IF ISNULL(@sDeletedRowIds, '') <> ''
BEGIN
    UPDATE lr
    SET 
        lr.is_pod_created = 0,
        lr.is_pod_upload = 0
    FROM tbl_lr_head lr
    WHERE lr.row_id IN (
        SELECT TRY_CAST(value AS BIGINT)
        FROM STRING_SPLIT(@sDeletedRowIds, ',')
        WHERE TRY_CAST(value AS BIGINT) IS NOT NULL
    )
    OR lr.lr_id IN (
        SELECT value 
        FROM STRING_SPLIT(@sDeletedRowIds, ',')
    );
END


        --------------------------------------------
        -- DEBUG (OPTIONAL)
        --------------------------------------------
        IF @lIsNewEntry = 1
        BEGIN
            PRINT 'Generated POD Entry No: ' + ISNULL(@sNewPODEntryNo, '');
        END

        PRINT 'Row ID: ' + CAST(@nRowId AS VARCHAR);

        --------------------------------------------
        -- FINAL OUTPUT
        --------------------------------------------
        SELECT row_id 
        FROM TBL_DS_HEAD 
        WHERE row_id = @nRowId;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN;

        DECLARE @ErrorMessage NVARCHAR(MAX) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();

        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH

END
GO