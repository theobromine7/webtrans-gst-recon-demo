IF EXISTS (
    SELECT 1 FROM sys.objects 
    WHERE name = 'lgt_sp_postSaveGRNEntity' 
    AND type = 'P'
)
DROP PROCEDURE lgt_sp_postSaveGRNEntity;
GO

CREATE PROCEDURE lgt_sp_postSaveGRNEntity
(
    @nRowId INT,    
    @lIsNewEntry BIT,    
    @nLoginBranchRowId INT,
	--@nLoginUserRowId Int , 
    @sFinancialYear VARCHAR(4),    
    @sAddedRowIds VARCHAR(3000),    
    @sDeletedRowIds VARCHAR(3000),    
    @sJsonEntity VARCHAR(MAX) 
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

    ------------------------------------------------------------
    -- JSON VALUES
    ------------------------------------------------------------
    DECLARE @DepartmentRowId INT,
            @BranchRowId INT,
            @State INT,
            @TripCategory INT,
            @sNewGrnNo VARCHAR(20);

    SELECT
        @DepartmentRowId = JSON_VALUE(@sJsonEntity, '$.DepartmentRowId'),
        @BranchRowId     = JSON_VALUE(@sJsonEntity, '$.BranchRowId'),
        @State           = JSON_VALUE(@sJsonEntity, '$.State'),
        @TripCategory    = JSON_VALUE(@sJsonEntity, '$.TripCategory');

    ------------------------------------------------------------
    -- Generate GRN Number
    ------------------------------------------------------------
    IF @lIsNewEntry = 1
    BEGIN
        EXEC lgt_sp_generate_doc_SeriesNumber
             @DepartmentRowId = @DepartmentRowId,
             @BranchRowId     = @nLoginBranchRowId,
             @State           = @State,
             @TripCategory    = @TripCategory,
             @ComponentName   = 'GRN',
             @GeneratedSeriesNumber = @sNewGrnNo OUTPUT;

        UPDATE TBL_GRN_HEAD
        SET grn_no = @sNewGrnNo
        WHERE row_id = @nRowId;
    END

    ------------------------------------------------------------
    -- STATUS UPDATE 
    ------------------------------------------------------------
    DECLARE @AssetType INT = dbo.rwf_fn_getAppListElmRowId('ITEM_NATURE','ASSET');
    DECLARE @GoodsType INT = dbo.rwf_fn_getAppListElmRowId('ITEM_NATURE','GOODS');
    DECLARE @GrnApprove INT = dbo.rwf_fn_getAppListElmRowId('PO_STATUS','APPROVED');
    DECLARE @GrnReject INT = dbo.rwf_fn_getAppListElmRowId('PO_STATUS','REJECTED');
    DECLARE @InStock INT = dbo.rwf_fn_getAppListElmRowId('REQUISITION_STOCK_STATUS','IN_STOCK');
 DECLARE @LowStock INT = dbo.rwf_fn_getAppListElmRowId('REQUISITION_STOCK_STATUS','LOW_STOCK');


    SELECT @BranchRowId = createdBranch
    FROM TBL_GRN_HEAD 
    WHERE row_id = @nRowId;

    DECLARE @grnstatusfrompage INT;
    SELECT @grnstatusfrompage = stock_status2app_list_elm
    FROM TBL_GRN_HEAD
    WHERE row_id = @nRowId;

    IF(@grnstatusfrompage = 999539051)
        UPDATE TBL_GRN_HEAD 
        SET stock_status2app_list_elm = @GrnApprove 
        WHERE row_id = @nRowId;

    IF(@grnstatusfrompage = 999539049)
        UPDATE TBL_GRN_HEAD 
        SET stock_status2app_list_elm = @GrnReject 
        WHERE row_id = @nRowId;

    ------------------------------------------------------------
    -- FINAL CHECK
    ------------------------------------------------------------
    DECLARE @IsFinal BIT;
    SELECT @IsFinal = ISNULL(IsFinal,0)
    FROM TBL_GRN_HEAD
    WHERE row_id = @nRowId;

	update TBL_ITEM_PURCHASE set is_used=1
	where row_id in (
	select stock_det2item_master from TBL_GRN_DETAIL where stock_det2stock_head=@nRowId)
	

    IF (@IsFinal = 1)
    BEGIN
	 exec LGT_SP_GRN_PURCHASE_POSTING_AUTHORISED @nRowId;
	--Update TBL_GRN_HEAD
	--Set approve2user = @nLoginUserRowId
	--Where row_id = @nRowId
    -- GOODS INSERT
        INSERT INTO TBL_INVENTORY
        (
            row_id, quantity, rate, amount,
            cgst, sgst, igst, ugst,
            discount, tcs,
            stock_det2item_master,
            stock_det2purchase_master,
            stock_det2stock_head,
            stock_det2unitapp_list,
            tyre_no,
            cost_center2cost_centres,
            serial_no,
            inv2grndet,
            inv2grnhead,
            branch2branch,
            quantity_out,
            create_date,
            _f_obj,
			_f_obj_id,
			_f_row_id,
			_f_det_row_id


        )
        SELECT
            NEXT VALUE FOR seq_INVENTORY,
            grnd.quantity,
            grnd.rate,
            grnd.amount,
            grnd.cgst,
            grnd.sgst,
            grnd.igst,
            grnd.ugst,
            grnd.discount,
            grnd.tcs,
            grnd.stock_det2item_master,
            grnd.stock_det2item_master,
            grnd.stock_det2stock_head,
            grnd.stock_det2unitapp_list,
            grnd.tyre_no,
            grnd.cost_center2cost_centres,
            grnd.serial_no,
            grnd.row_id,
            @nRowId,
            @BranchRowId,
            0,
            GETDATE(),
            'GRN'
			, 1
			 ,@nRowId,
           grnd.row_id
        FROM TBL_GRN_DETAIL grnd
        INNER JOIN TBL_ITEM_PURCHASE ip
            ON ip.row_id = grnd.stock_det2item_master
        WHERE ip.ITEM_NATURE = @GoodsType
          AND grnd.stock_det2stock_head = @nRowId;

   
    -- ASSET INSERT
        ;WITH Numbers AS
        (
            SELECT 1 AS n
            UNION ALL
            SELECT n + 1 FROM Numbers WHERE n < 10000
        )
        INSERT INTO TBL_INVENTORY
        (
            row_id, quantity, rate, amount,
            cgst, sgst, igst, ugst,
            discount, tcs,
            stock_det2item_master,
            stock_det2purchase_master,
            stock_det2stock_head,
            stock_det2unitapp_list,
            tyre_no,
            cost_center2cost_centres,
            serial_no,
            inv2grndet,
            inv2grnhead,
            branch2branch,
            quantity_out,
            create_date,
            _f_obj,
			_f_obj_id,
			_f_row_id,
			_f_det_row_id
			,stock_status2app_list_elm
        )
        SELECT
            NEXT VALUE FOR seq_INVENTORY,
            1,
            grnd.rate,
            grnd.rate,
            grnd.cgst,
            grnd.sgst,
            grnd.igst,
            grnd.ugst,
            grnd.discount,
            grnd.tcs,
            grnd.stock_det2item_master,
            grnd.stock_det2item_master,
            grnd.stock_det2stock_head,
            grnd.stock_det2unitapp_list,
            grnd.tyre_no,
            grnd.cost_center2cost_centres,
            grnd.serial_no,
            grnd.row_id,
            @nRowId,
            @BranchRowId,
            0,
            GETDATE(),
            'GRN'
			, 1
			 ,@nRowId,
           grnd.row_id
		   ,@InStock
        FROM TBL_GRN_DETAIL grnd
        INNER JOIN TBL_ITEM_PURCHASE ip
            ON ip.row_id = grnd.stock_det2item_master
        INNER JOIN Numbers n
            ON n.n <= grnd.quantity
        WHERE ip.ITEM_NATURE = @AssetType
          AND grnd.stock_det2stock_head = @nRowId
        OPTION (MAXRECURSION 0);

    

;WITH ItemBalance AS
(
    SELECT 
        inv.stock_det2item_master AS ItemId,
        inv.branch2branch,
        SUM(ISNULL(inv.quantity,0)) - SUM(ISNULL(inv.quantity_out,0)) AS BalanceQty
    FROM TBL_INVENTORY inv
    WHERE inv.branch2branch = @BranchRowId
	and isnull(inv.stock_status2app_list_elm,0)in (0,@InStock)
      AND inv.stock_det2item_master IN 
        (SELECT stock_det2item_master 
         FROM TBL_GRN_DETAIL 
         WHERE stock_det2stock_head = @nRowId)
    GROUP BY inv.stock_det2item_master, inv.branch2branch
)
SELECT 
    ib.ItemId,
    ib.branch2branch,
    ib.BalanceQty,
    ISNULL(ip.min_qty,0) AS MinQty
INTO #ItemBalance
FROM ItemBalance ib
LEFT JOIN TBL_ITEM_PURCHASE ip
    ON ip.row_id = ib.ItemId;

------------------------------------------------------------
-- NEGATIVE STOCK CHECK
------------------------------------------------------------
IF EXISTS (SELECT 1 FROM #ItemBalance WHERE BalanceQty < 0)
BEGIN
    DECLARE @ItemName VARCHAR(200),
            @BalanceQty FLOAT,
            @ErrorMsg VARCHAR(500);

    SELECT TOP 1 
        @ItemName = ip.ITEM_NAME,
        @BalanceQty = ib.BalanceQty
    FROM #ItemBalance ib
    INNER JOIN TBL_ITEM_PURCHASE ip
        ON ip.row_id = ib.ItemId
    WHERE ib.BalanceQty < 0;

    SET @ErrorMsg =
        'Balance quantity is negative for Item: '
        + ISNULL(@ItemName,'Unknown Item')
        + ' | Balance Qty: '
        + CAST(@BalanceQty AS VARCHAR(30));

    THROW 51001, @ErrorMsg, 1;
END

------------------------------------------------------------
-- UPDATE EXISTING STOCK BALANCE
------------------------------------------------------------
UPDATE sb
SET sb.quantity = ib.BalanceQty,
    sb.status2app_elm = CASE 
                            WHEN ib.BalanceQty > ib.MinQty THEN @InStock
                            ELSE @LowStock
                        END,
    sb.LastUpdated = GETDATE()
FROM TBL_INVENTORY_STOCKBALANCE sb
INNER JOIN #ItemBalance ib
    ON sb.Item2Item_purchase = ib.ItemId
   AND sb.branch2branch = ib.branch2branch;

------------------------------------------------------------
-- INSERT NEW STOCK BALANCE
------------------------------------------------------------
INSERT INTO TBL_INVENTORY_STOCKBALANCE
(
    row_id,
    Item2Item_purchase,
    branch2branch,
    quantity,
    status2app_elm,
    LastUpdated
)
SELECT 
    NEXT VALUE FOR seq_INVENTORY_STOCKBALANCE,
    ib.ItemId,
    ib.branch2branch,
    ib.BalanceQty,
    CASE 
        WHEN ib.BalanceQty > ib.MinQty THEN @InStock
        ELSE @LowStock
    END,
    GETDATE()
FROM #ItemBalance ib
WHERE NOT EXISTS (
    SELECT 1 
    FROM TBL_INVENTORY_STOCKBALANCE sb
    WHERE sb.Item2Item_purchase = ib.ItemId
      AND sb.branch2branch = ib.branch2branch
);

DROP TABLE #ItemBalance;


    END

        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END
GO
