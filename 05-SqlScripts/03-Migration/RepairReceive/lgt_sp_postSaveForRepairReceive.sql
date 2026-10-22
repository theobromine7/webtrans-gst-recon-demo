IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_postSaveForRepairReceive')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_postSaveForRepairReceive;
END
GO

CREATE PROC dbo.lgt_sp_postSaveForRepairReceive
(
    @nRowId INT,
    @lIsNewEntry BIT,
    @nLoginBranchRowId INT,
    @sFinancialYear VARCHAR(4),
    @sAddedRowIds VARCHAR(3000),
    @sDeletedRowIds VARCHAR(3000),
    @sJsonEntity VARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sCustomErrMsg VARCHAR(500) = '';

    DECLARE
        @sNewRPRCVNo VARCHAR(20) = '',
        @DepartmentRowId INT,
        @BranchRowId INT,
        @State INT,
        @TripCategory INT,
        @IsFinal INT = 0;

    SELECT
        @DepartmentRowId = NULL,
        @BranchRowId = @nLoginBranchRowId,
        @State = NULL,
        @TripCategory = NULL;

    IF @lIsNewEntry = 1
    BEGIN
        EXEC lgt_sp_generate_doc_SeriesNumber
            @DepartmentRowId = @DepartmentRowId,
            @BranchRowId = @nLoginBranchRowId,
            @State = @State,
            @TripCategory = @TripCategory,
            @ComponentName = 'AssetRepairReceive',
            @GeneratedSeriesNumber = @sNewRPRCVNo OUTPUT;

        UPDATE TBL_REPAIR_RECEIVE_HEAD
        SET reprec_id = @sNewRPRCVNo
        WHERE row_id = @nRowId;
    END;

    SELECT
        @IsFinal = ISNULL(IsFinal, 0)
    FROM TBL_REPAIR_RECEIVE_HEAD
    WHERE row_id = @nRowId;

    IF @IsFinal = 1
    BEGIN
        EXEC lgt_sp_extended_postsave_repair_receive
            @nRowId;
    END;


	IF @IsFinal = 1
BEGIN
    DECLARE @RepairIssueHeadId INT;

    SELECT @RepairIssueHeadId = row_id2repair_issue_head
    FROM TBL_REPAIR_RECEIVE_HEAD
    WHERE row_id = @nRowId;

    -- Update Asset Repair Head Status to Closed
    UPDATE TBL_REPAIR_ISSUE_HEAD
    SET
        status2_app_list = 999539158,      -- Closed Status RowId
        update_date = GETDATE()
    WHERE row_id = @RepairIssueHeadId;


	DECLARE @RepairStatus INT;

    SET @RepairStatus = dbo.rwf_fn_getAppListElmRowId(
                            'REQUISITION_STOCK_STATUS',
                            'REPAIR'
                        );

    UPDATE INV
    SET INV.stock_status2app_list_elm = @RepairStatus
    FROM TBL_INVENTORY INV
    INNER JOIN TBL_REPAIR_RECEIVE_Detail RRD
        ON RRD.row_id2item_master = INV.row_id
    WHERE RRD.row_id2rpr_rcv_head = @nRowId;
END;




    PRINT @sNewRPRCVNo;
    PRINT 'end of no. series generation';

    SELECT row_id
    FROM TBL_REPAIR_RECEIVE_HEAD
    WHERE row_id = @nRowId;

    GOTO Normal_Exit;

Custom_Error_Exit:
    THROW 50001, @sCustomErrMsg, 0;

Normal_Exit:
    RETURN;
END;
GO