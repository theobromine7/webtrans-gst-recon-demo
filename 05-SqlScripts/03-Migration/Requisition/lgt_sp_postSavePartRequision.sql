

IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_postSavePartRequision')
      AND type = 'P'
)
DROP PROCEDURE lgt_sp_postSavePartRequision;
GO

CREATE PROCEDURE [dbo].[lgt_sp_postSavePartRequision]  
    @nRowId                BIGINT = NULL,  
    @lIsNewEntry           BIT = NULL,  
    @nLoginBranchRowId     BIGINT = NULL,  
    @sFinancialYear        NVARCHAR(50) = NULL,  
    @sAddedRowIds          NVARCHAR(MAX) = '',  
    @sDeletedRowIds        NVARCHAR(MAX) = '',  
    @sJsonEntity           NVARCHAR(MAX) = '',  
    @lIsNewEntryAdvance    BIT = 0  
AS   
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @sNewRequisitionId VARCHAR(20);


			update TBL_ITEM_PURCHASE set is_used=1
	where row_id in (
	select req_det2partno from Tbl_Requisition_Details where req_det2req_head=@nRowId)
	
      
		 ------------------------------------------------------------
    -- STATUS UPDATE 
    ------------------------------------------------------------
    DECLARE @IssueInitiated INT = dbo.rwf_fn_getAppListElmRowId('PARTS_REQUIRED','ISSUE_INITIATED');
    DECLARE @IssuedStatus INT = dbo.rwf_fn_getAppListElmRowId('PARTS_REQUIRED','ISSUED');
	        DECLARE @RejectedStatusId INT=dbo.rwf_fn_getAppListElmRowId('REQUISION_STATUS','REJECTED');

    DECLARE @ApprovedStatusId INT=dbo.rwf_fn_getAppListElmRowId('REQUISION_STATUS','APPROVED');
	DECLARE @OutOfStock INT=dbo.rwf_fn_getAppListElmRowId('REQUISITION_STOCK_STATUS','OUT_OF_STOCK'); 
	DECLARE @LowStock INT=dbo.rwf_fn_getAppListElmRowId('REQUISITION_STOCK_STATUS','LOW_STOCK');
	DECLARE @InStock INT=dbo.rwf_fn_getAppListElmRowId('REQUISITION_STOCK_STATUS','IN_STOCK');
	--SELECT * FROM TBL_APP_LIST_ELM WHERE list_elm2app_list =(select top 1 row_id from TBL_APP_LIST where list_ref='REQUISITION_STOCK_STATUS') AND LOWER(name) = 'Out of Stock';
	--SELECT top 1 @LowStock = row_id FROM TBL_APP_LIST_ELM WHERE list_elm2app_list =(select top 1 row_id from TBL_APP_LIST where list_ref='REQUISITION_STOCK_STATUS') AND LOWER(name) = 'Low Stock';
	--SELECT top 1 @InStock = row_id FROM TBL_APP_LIST_ELM WHERE list_elm2app_list = (select top 1 row_id from TBL_APP_LIST where list_ref='REQUISITION_STOCK_STATUS') AND LOWER(name) = 'In Stock';
        /* ===============================
           NEW MODE → GENERATE REQ NO
           =============================== */
        IF @lIsNewEntry = 1
        BEGIN
            EXEC lgt_sp_generate_doc_SeriesNumber
                @BranchRowId = @nLoginBranchRowId,
                @ComponentName = 'REQUISITION',
                @GeneratedSeriesNumber = @sNewRequisitionId OUTPUT;

            UPDATE TBL_REQUISITION_HEAD
            SET req_no = @sNewRequisitionId
            WHERE row_id = @nRowId;
        END


		 --------------------------------------------------------------
   --     -- JOB CARD LINKED → CHANGE PR TO SR
   --     ------------------------------------------------------------

   --     DECLARE @nJobCardRowId BIGINT;

   --     SELECT
   --         @nJobCardRowId = ISNULL(requisition2jobcard, 0)
   --     FROM TBL_REQUISITION_HEAD
   --     WHERE row_id = @nRowId;

   --     IF ISNULL(@nJobCardRowId, 0) <> 0
   --     BEGIN

   --         SET @sNewRequisitionId =
   --             'SR' +
   --             SUBSTRING(
   --                 @sNewRequisitionId,
   --                 3,
   --                 LEN(@sNewRequisitionId)
   --             );

   --         UPDATE TBL_REQUISITION_HEAD
   --         SET req_no = @sNewRequisitionId
   --         WHERE row_id = @nRowId;

   --     END


   ------------------------------------------------------------
-- JOB CARD LINKED → CHANGE PR TO SR
------------------------------------------------------------

DECLARE @nJobCardRowId BIGINT;
DECLARE @sExistingReqNo VARCHAR(50);

SELECT
    @nJobCardRowId = ISNULL(requisition2jobcard, 0),
    @sExistingReqNo = req_no
FROM TBL_REQUISITION_HEAD
WHERE row_id = @nRowId;


IF ISNULL(@nJobCardRowId, 0) <> 0
BEGIN
    -- Use existing requisition number in edit mode
    SET @sExistingReqNo = ISNULL(@sExistingReqNo, '');

    -- Convert PR to SR only if it is not already SR
    IF LEFT(UPPER(@sExistingReqNo), 2) <> 'SR'
    BEGIN
        SET @sNewRequisitionId =
            'SR' + SUBSTRING(
                @sExistingReqNo,
                3,
                LEN(@sExistingReqNo)
            );

        UPDATE TBL_REQUISITION_HEAD
        SET req_no = @sNewRequisitionId
        WHERE row_id = @nRowId;
    END
END
;

declare @nRequisitionStatus int ,@tableid varchar(20);
 SELECT @nRequisitionStatus = req_status2app_list_elm    FROM TBL_REQUISITION_HEAD     WHERE row_id = @nRowId
SELECT @tableid =(SELECT TOP 1 tbl_id FROM tbl_nms WHERE name = 'REQ_HEAD')   
if (@nRequisitionStatus = @RejectedStatusId)
begin
    -- remember which part / branch each deleted inventory row belonged to
    DECLARE @RejAffected TABLE (PartId BIGINT, BranchId BIGINT);

    DELETE FROM TBL_INVENTORY
    OUTPUT deleted.stock_det2item_master, deleted.branch2branch
      INTO @RejAffected (PartId, BranchId)
    WHERE _f_obj = 'REQ'
      AND _f_row_id = @nRowId;

    -- recalculate the balance once per part + branch, from what is left in tbl_inventory
    DECLARE @RejBalances TABLE (PartId BIGINT, BranchId BIGINT, Bal DECIMAL(18,2));

    INSERT INTO @RejBalances (PartId, BranchId, Bal)
    SELECT d.PartId, d.BranchId,
           dbo.lgt_fn_GetItemBalanceStock(d.PartId, d.BranchId)
    FROM  (SELECT DISTINCT PartId, BranchId
           FROM @RejAffected
           WHERE PartId IS NOT NULL AND BranchId IS NOT NULL) d;

    -- update existing stock balance rows
    UPDATE sb
    SET sb.quantity = b.Bal,
        sb.status2app_elm =
            CASE WHEN b.Bal <= 0 THEN @OutOfStock
                 WHEN b.Bal > 0  THEN @InStock
                 ELSE @LowStock END,
        sb.LastUpdated = GETDATE()
    FROM tbl_inventory_StockBalance sb
    JOIN @RejBalances b
      ON sb.Item2Item_purchase = b.PartId
     AND sb.branch2branch      = b.BranchId;

    
    INSERT INTO tbl_inventory_StockBalance
           (row_id, Item2Item_purchase, branch2branch, quantity, status2app_elm, LastUpdated)
    SELECT NEXT VALUE FOR seq_INVENTORY_STOCKBALANCE,
           b.PartId, b.BranchId, b.Bal,
           CASE WHEN b.Bal <= 0 THEN @OutOfStock
                WHEN b.Bal > 0  THEN @InStock
                ELSE @LowStock END,
           GETDATE()
    FROM @RejBalances b
    WHERE NOT EXISTS (SELECT 1 FROM tbl_inventory_StockBalance sb
                      WHERE sb.Item2Item_purchase = b.PartId
                        AND sb.branch2branch      = b.BranchId);
end
IF @nRequisitionStatus=@ApprovedStatusId 

BEGIN
 DECLARE @jc_status INT = dbo.rwf_fn_getAppListElmRowId('JOBCARD_OPSSTATUS','COMPLETE');

    DECLARE @vehicle_status INT = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','UNDER_MAINTENANCE');
    DECLARE @ReadyForLoadingvehicle_status INT = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','ReadyForLoading');

 --   UPDATE vm
 --   SET veh_status2app_list_elm =
 --       CASE 
 --           WHEN rh.req_status2app_list_elm = @ApprovedStatusId 
	--		OR jc.ops_status2app_elm = @jc_status
 --               THEN @ReadyForLoadingvehicle_status
 --           ELSE @vehicle_status
 --       END
 --   FROM TBL_VEHICLE_MASTER vm
 --   INNER JOIN TBL_JOBCARD_HEAD jc  ON jc.vehicle2vehicle = vm.row_id
	--INNER JOIN TBL_REQUISITION_HEAD rh ON rh.jobcard2head = jc.row_id
 --   WHERE rh.row_id = @nRowId;

  DROP TABLE IF EXISTS #IssueParts;
CREATE TABLE #IssueParts
(
    RowNum INT IDENTITY(1,1),
    ReqDetailRowId BIGINT,
    PartId BIGINT,
    IssueQty DECIMAL(18,2),
    BalanceQty DECIMAL(18,2)
);

INSERT INTO #IssueParts (ReqDetailRowId, PartId, IssueQty)
SELECT
    rd.row_id,
    rd.req_det2partno,
    rd.issue_quantity
FROM TBL_REQUISITION_DETAILS rd
WHERE rd.req_det2req_head = @nRowId
  AND rd.reqdet_status2app_list_elm = @IssueInitiated
  AND ISNULL(rd.issue_quantity,0) > 0;

DECLARE 
    @i INT = 1,
    @max INT,
    @PartId BIGINT,
    @IssueQty DECIMAL(18,2),
    @ReqDetailRowId BIGINT,
    @BalanceQty DECIMAL(18,2);

SELECT @max = MAX(RowNum) FROM #IssueParts;

WHILE @i <= @max
BEGIN
  SELECT  @PartId = PartId, @IssueQty = IssueQty, @ReqDetailRowId = ReqDetailRowId  FROM #IssueParts WHERE RowNum = @i;

 INSERT INTO tbl_inventory
  (row_id, _f_obj_id, _f_row_id, _f_det_row_id, _f_obj,branch2branch,quantity_out,create_date,serial_no,stock_det2item_master,
            stock_det2purchase_master)
  VALUES ( NEXT VALUE FOR seq_INVENTORY,@tableid,@nRowId,@ReqDetailRowId,'REQ',@nLoginBranchRowId,@IssueQty,GETDATE(),0,@PartId,@PartId);

	--UPDATE inv
   --SET
   --     _f_obj_id = @tableid,
  --      _f_row_id = @nRowId,
  --      _f_det_row_id = @ReqDetailRowId,
  --      _f_obj = 'REQ',
  --      quantity_out = @IssueQty,
  --      branch2branch = @nLoginBranchRowId
  --  FROM tbl_inventory inv
  --  JOIN (
  --      SELECT TOP 1 row_id
  --      FROM tbl_inventory
  --      WHERE stock_det2item_master = @PartId
  --      ORDER BY row_id DESC
  --  ) x ON inv.row_id = x.row_id;

    ------------------------------------------------------------
    -- 1️⃣ GET CURRENT BALANCE FIRST
    ------------------------------------------------------------
    SELECT @BalanceQty = dbo.lgt_fn_GetItemBalanceStock(@PartId, @nLoginBranchRowId);
	--print 'BalanceQty:' + CAST(@BalanceQty AS VARCHAR(20)) ;

    ------------------------------------------------------------
    -- 2️⃣ CHECK STOCK BEFORE ISSUE (FIXED POSITION)
    ------------------------------------------------------------
    IF @BalanceQty < 0
    BEGIN
        DECLARE @ErrMsg VARCHAR(500);

        SET @ErrMsg =
            'Insufficient stock for PartId: ' + CAST(@PartId AS VARCHAR(20)) +
            ' | Required: ' + CAST(@IssueQty AS VARCHAR(20)) +
            ' | Available: ' + CAST(@BalanceQty AS VARCHAR(20));

       -- THROW 51001, @ErrMsg, 1;
	    UPDATE #IssueParts
    SET BalanceQty = @BalanceQty
    WHERE RowNum = @i;

    -- Optional: keep status as IssueInitiated / Pending
    -- (DO NOT mark as Issued)

    SET @i = @i + 1;
    CONTINUE;
    END

    ------------------------------------------------------------
    -- 3️⃣ UPDATE INVENTORY (ONLY IF STOCK OK)
    ------------------------------------------------------------
    --UPDATE inv
    --SET
    --    _f_obj_id = (SELECT TOP 1 tbl_id FROM tbl_nms WHERE name = 'REQ_HEAD'),
    --    _f_row_id = @nRowId,
    --    _f_det_row_id = @ReqDetailRowId,
    --    _f_obj = 'REQ',
    --    quantity_out = @IssueQty,
    --    branch2branch = @nLoginBranchRowId
    --FROM tbl_inventory inv
    --JOIN (
    --    SELECT TOP 1 row_id
    --    FROM tbl_inventory
    --    WHERE stock_det2item_master = @PartId
    --    ORDER BY row_id DESC
    --) x ON inv.row_id = x.row_id;

    ------------------------------------------------------------
    -- 4️⃣ RECALCULATE BALANCE AFTER ISSUE
    ------------------------------------------------------------
   -- SELECT @BalanceQty = dbo.lgt_fn_GetItemBalanceStock(@PartId, @nLoginBranchRowId);

    ------------------------------------------------------------
    -- 5️⃣ UPDATE / INSERT STOCK BALANCE (UNCHANGED LOGIC)
    ------------------------------------------------------------
    IF EXISTS (
        SELECT 1
        FROM tbl_inventory_StockBalance
        WHERE Item2Item_purchase = @PartId
          AND branch2branch = @nLoginBranchRowId
    )
    BEGIN
        UPDATE tbl_inventory_StockBalance
        SET 
            quantity = @BalanceQty,
            status2app_elm = 
                CASE 
                    WHEN @BalanceQty <= 0 THEN @OutOfStock
                    WHEN @BalanceQty > 0 THEN @InStock
                    ELSE @LowStock
                END
        WHERE Item2Item_purchase = @PartId
          AND branch2branch = @nLoginBranchRowId;
    END
    ELSE
    BEGIN
        INSERT INTO tbl_inventory_StockBalance
        (
            row_id,
            Item2Item_purchase,
            branch2branch,
            quantity,
            status2app_elm,
            LastUpdated
        )
        VALUES
        (
            NEXT VALUE FOR seq_INVENTORY_STOCKBALANCE,
            @PartId,
            @nLoginBranchRowId,
            @BalanceQty,
            CASE 
                WHEN @BalanceQty <= 0 THEN @OutOfStock
                WHEN @BalanceQty > 0 THEN @InStock
                ELSE @LowStock
            END,
            GETDATE()
        );
    END

    ------------------------------------------------------------
    -- 6️⃣ STORE BALANCE
    ------------------------------------------------------------
    UPDATE #IssueParts 
    SET BalanceQty = @BalanceQty  
    WHERE RowNum = @i;

    ------------------------------------------------------------
    -- 7️⃣ MARK ONLY CURRENT DETAIL AS ISSUED (FIXED SAFELY)
    ------------------------------------------------------------
    UPDATE TBL_REQUISITION_DETAILS
    SET reqdet_status2app_list_elm = @IssuedStatus
    WHERE row_id = @ReqDetailRowId
      AND reqdet_status2app_list_elm = @IssueInitiated;
	-- AND req_det2partno=@PartId;
    SET @i = @i + 1;
END

  /* =====================================================
           FIFO INVENTORY ISSUE (ONLY FIRST TIME)
           ===================================================== */
      --DROP TABLE IF EXISTS #InvFIFO;
      --  CREATE TABLE #InvFIFO
      --  (
      --      InventoryRowId BIGINT,
      --      PartId BIGINT,
      --      InvQty DECIMAL(18,2),
      --      TotalIssueQty DECIMAL(18,2),
      --      RunningQty DECIMAL(18,2),
      --      ReqDetailRowId BIGINT
      --  );

      --  ;WITH IssueQty AS
      --  (
      --      SELECT
      --          rd.row_id AS ReqDetailRowId,
      --          rd.req_det2partno AS PartId,
      --          ISNULL(rd.issue_quantity,0) AS TotalIssueQty
      --      FROM TBL_REQUISITION_DETAILS rd
      --      WHERE rd.req_det2req_head = @nRowId
      --        AND rd.reqdet_status2app_list_elm = @IssueInitiated  
      --        AND ISNULL(rd.issue_quantity,0) > 0
      --  )
      --  INSERT INTO #InvFIFO
      --  SELECT
      --      inv.row_id,
      --      iq.PartId,
      --      inv.quantity,
      --      iq.TotalIssueQty,
      --      SUM(inv.quantity) OVER
      --      (
      --          PARTITION BY inv.stock_det2item_master
      --          ORDER BY inv.row_id
      --          ROWS UNBOUNDED PRECEDING
      --      ),
      --      iq.ReqDetailRowId
      --  FROM TBL_INVENTORY inv
      --  JOIN IssueQty iq
      --      ON iq.PartId = inv.stock_det2item_master
      --  WHERE inv.quantity > 0;

        /* ===============================
           DEDUCT INVENTORY (FIFO)
           =============================== */
        --UPDATE inv
        --SET inv.quantity =
        --    CASE
        --        WHEN f.RunningQty <= f.TotalIssueQty THEN 0
        --        WHEN f.RunningQty - f.InvQty < f.TotalIssueQty
        --            THEN f.RunningQty - f.TotalIssueQty
        --        ELSE inv.quantity
        --    END
        --FROM TBL_INVENTORY inv
        --JOIN #InvFIFO f ON f.InventoryRowId = inv.row_id;

        --DROP TABLE #InvFIFO;

        /* ===============================
           MARK DETAILS AS ISSUED
           =============================== */
        
	 -- 🔥 VEHICLE STATUS UPDATE (FOR BOTH INSERT & UPDATE)

  
END

      
        COMMIT TRAN;

        SELECT
            @nRowId AS Result,
            'PartRequisition saved successfully.' AS StatusMsg;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;

        SELECT
            -1 AS Result,
            ERROR_MESSAGE() AS ErrorMsg;
    END CATCH
END
GO
