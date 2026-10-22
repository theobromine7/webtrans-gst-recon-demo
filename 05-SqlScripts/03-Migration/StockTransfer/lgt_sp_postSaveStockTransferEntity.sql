
IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_postSaveStockTransferEntity') 
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_postSaveStockTransferEntity;
END
GO
CREATE PROC lgt_sp_postSaveStockTransferEntity
(
    @nRowId INT,  
    @lIsNewEntry BIT,    
    @nLoginBranchRowId INT,    
    @sFinancialYear VARCHAR(4),    
    @sAddedRowIds VARCHAR(3000),    
    @sDeletedRowIds VARCHAR(3000),    
    @sJsonEntity VARCHAR(MAX),
    @lRowId INT
)
AS    
BEGIN    
    DECLARE @sCustomErrMsg VARCHAR(500) = '';
    DECLARE @nStatusElmRowId INT,@isFinal int;

    DECLARE @lPageSource BIT;
    DECLARE @nFromBranch INT,
            @nToBranch INT;

    /*  VARIABLES FOR NUMBER GENERATION */
   DECLARE 
    @DepartmentRowId INT,
    @BranchRowId INT,
    @State INT,
    @TripCategory INT,
    @sNewTransferNo VARCHAR(20);
/* GET VALUES FROM JSON  */
SELECT
    @DepartmentRowId = JSON_VALUE(@sJsonEntity, '$.DepartmentRowId'),
    @BranchRowId     = JSON_VALUE(@sJsonEntity, '$.BranchRowId'),
    @State           = JSON_VALUE(@sJsonEntity, '$.State'),
    @TripCategory    = JSON_VALUE(@sJsonEntity, '$.TripCategory');

/* NUMBER GENERATION START */
IF @lIsNewEntry = 1
BEGIN
    EXEC lgt_sp_generate_doc_SeriesNumber
        @DepartmentRowId       = @DepartmentRowId,
        @BranchRowId           = @nLoginBranchRowId,
        @State                 = @State,
        @TripCategory          = @TripCategory,
        @ComponentName         = 'STOCKTRANSFER',
        @GeneratedSeriesNumber = @sNewTransferNo OUTPUT;

    UPDATE TBL_TRANSFER_HEAD
    SET transferno = @sNewTransferNo
    WHERE row_id = @nRowId;
END
/*  NUMBER GENERATION END */

select @isFinal=isnull(isFinal,0) from TBL_TRANSFER_HEAD  WHERE row_id = @nRowId;


    /* Get PageSource from JSON */
    SELECT @lPageSource = JSON_VALUE(@sJsonEntity, '$.stocktransferHead.PageSource');

    /*TRANSFER (PageSource = 0) */
    IF (@lPageSource = 0)
    BEGIN
        SELECT @nStatusElmRowId = row_id
        FROM tbl_app_list_elm
        WHERE elm_ref = 'LINK_TO_TRANSFER';
    END
    /* RECEIVE (PageSource = 1) */
    ELSE
    BEGIN
        /* Get FROM branch from transfer head */
        SELECT 
            @nFromBranch = trans_to_br2branch
        FROM TBL_TRANSFER_HEAD
        WHERE row_id = @nRowId;

        /* Get TO branch from LR head */
        SELECT 
            @nToBranch = lr_to2branch
        FROM tbl_lr_head
        WHERE row_id IN (
            SELECT transdet2lr_head
            FROM TBL_TRANSFER_DETAILS
            WHERE transdet2transfer_head = @nRowId
        );

        /* Decide status based on branch comparison */
		 IF (@lPageSource  <>  0)
    BEGIN
        IF (@nFromBranch = @nToBranch)
        BEGIN
            SELECT @nStatusElmRowId = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','UNLOADED');
        END
        ELSE
        BEGIN
            SELECT @nStatusElmRowId = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CROSSING'); 
        END
		  /* Update LR status */
    UPDATE LR
    SET lr_ops_status2app_elm = @nStatusElmRowId
    FROM tbl_lr_head LR
    WHERE LR.row_id IN (
        SELECT transdet2lr_head
        FROM TBL_TRANSFER_DETAILS
        WHERE transdet2transfer_head = @nRowId
    );
    END
    END

  



 IF (@lPageSource = 1)
  



	IF EXISTS (
    SELECT 1
    FROM TBL_TRANSFER_HEAD
    WHERE row_id = @nRowId
      AND isReceived = 1
)
BEGIN
    UPDATE LR
    SET LR.lr_current_br2site = TH.trans_to_br2branch
    FROM tbl_lr_head LR
    INNER JOIN TBL_TRANSFER_DETAILS TD
        ON TD.transdet2lr_head = LR.row_id
    INNER JOIN TBL_TRANSFER_HEAD TH
        ON TH.row_id = TD.transdet2transfer_head
    WHERE TH.row_id = @nRowId;
END

	IF EXISTS (
        SELECT 1
        FROM TBL_TRANSFER_HEAD
        WHERE row_id = @nRowId
          AND ischngallrtobr = 1
    )
    BEGIN
        UPDATE LR
        SET LR.lr_to2branch = TH.trans_to_br2branch
        FROM tbl_lr_head LR
        INNER JOIN TBL_TRANSFER_DETAILS TD
            ON TD.transdet2lr_head = LR.row_id
        INNER JOIN TBL_TRANSFER_HEAD TH
            ON TH.row_id = TD.transdet2transfer_head
        WHERE TH.row_id = @nRowId;
    END
	if(@isFinal=1)
begin
exec lgt_sp_account_posting_stock_transfer @nRowId=@nRowId;
end
	--lr tracking--
	   DECLARE @UserId VARCHAR(50);
       DECLARE @TrackLrRowId INT;
      SELECT 
      @UserId = JSON_VALUE(@sJsonEntity, '$.UserId');
      SELECT TOP 1
      @TrackLrRowId = transdet2lr_head
      FROM TBL_TRANSFER_DETAILS
      WHERE transdet2transfer_head = @nRowId;
      EXEC lgt_sp_upsert_lr_tracking
      @nLrRowId = @TrackLrRowId,
      @nStatusRowId = @nStatusElmRowId,
      @nDocRowId = @nRowId,
      @sDocType = 'ST',
      @nLoginBranch = @nLoginBranchRowId,
      @UserId = @UserId,
      @nDelete = 0;     
      RETURN;
END;
GO








