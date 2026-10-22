    if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveTyreInventoryEntity') and type = 'P')
begin
   drop procedure lgt_sp_postSaveTyreInventoryEntity;
end

go
create procedure [dbo].lgt_sp_postSaveTyreInventoryEntity(  
   @nRowId int,  
   @lIsNewEntry bit,     
   @nLoginBranchRowId int,    
   @sFinancialYear varchar(4),     
   @sAddedRowIds varchar(3000),    
   @sDeletedRowIds varchar(3000),  
   @sJsonEntity varchar(max)  
)     
as  
begin   
 DECLARE @ErrMsg NVARCHAR(4000); 
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';  
   declare @sNewLhsNo varchar(20) = '';  
   DECLARE @IsFinal BIT;

SELECT @IsFinal = ISNULL(IsFinal, 0)
FROM TBL_Tyre_Inventory_Head
WHERE row_id = @nRowId;

update TBL_ITEM_PURCHASE set is_used=1
	where row_id in (
	select tyre_det2item_master from TBL_Tyre_Inventory_Detail where tyre_det2tyre_head=@nRowId)
	
    ------------------------------------------------------------
        DECLARE @AssetType INT = dbo.rwf_fn_getAppListElmRowId('ITEM_NATURE','ASSET');
        DECLARE @GoodsType INT = dbo.rwf_fn_getAppListElmRowId('ITEM_NATURE','GOODS');
        DECLARE @InStock INT = dbo.rwf_fn_getAppListElmRowId('REQUISITION_STOCK_STATUS','IN_STOCK');
        DECLARE @LowStock INT = dbo.rwf_fn_getAppListElmRowId('REQUISITION_STOCK_STATUS','LOW_STOCK');
		declare @tyreassetrowid int=0;
		select  top 1 @tyreassetrowid= row_id from TBL_ITEM_PURCHASE ip where ip.ITEM_NAME = 'TYRE' and ip.ITEM_NATURE=@AssetType
		 if(@tyreassetrowid=0)
		 BEGIN
		THROW 51002, 'TYRE item not created posted.', 1;
	    END;
	 update  TBL_Tyre_Inventory_Detail set tyre_det2item_master=@tyreassetrowid where tyre_det2tyre_head=@nRowId

IF (@IsFinal = 1)
BEGIN
	-- Prevent duplicate posting
	IF EXISTS (
		SELECT 1 
		FROM TBL_INVENTORY 
		WHERE _f_row_id = @nRowId 
			AND
			_f_obj = 'Tyre'
	)
	BEGIN
		THROW 51002, 'Tyre already posted.', 1;
	END;
  exec LGT_SP_TYRE_POSTING_AUTHORISED @nRowId;
  
            --------------------------------------------------------
            -- GOODS INSERT
            --------------------------------------------------------
            INSERT INTO TBL_INVENTORY
            (
                row_id, quantity, --rate, amount,cgst, sgst, igst, ugst, discount, tcs,
				stock_det2item_master,stock_det2purchase_master,
                --stock_det2stock_head,stock_det2unitapp_list,tyre_no,cost_center2cost_centres, 
				serial_no,inv2tyredet,inv2tyrehead,
                branch2branch,quantity_out,create_date,_f_obj,_f_obj_id,_f_row_id,_f_det_row_id
            )
            SELECT
                NEXT VALUE FOR seq_INVENTORY,
                bd.quantity, --bd.rate,bd.amount, itp.cgst, bd.sgst, bd.igst, bd.ugst,bd.discount, bd.tcs, 
				bd.tyre_det2item_master, bd.tyre_det2item_master,
                --bd.stock_det2stock_head,
				--bd.stock_det2unitapp_list,
				--bh.tyre_no, 
				--bd.cost_center2cost_centres,
				bd.serial_no, bd.row_id,
                @nRowId, @nLoginBranchRowId, 0, GETDATE(), 'Tyre', 1,@nRowId,bd.row_id
            FROM TBL_Tyre_Inventory_Detail bd
            INNER JOIN TBL_ITEM_PURCHASE itp  ON itp.row_id = bd.tyre_det2item_master
            WHERE itp.ITEM_NATURE = @GoodsType AND bd.tyre_det2tyre_head = @nRowId;
			  
            --------------------------------------------------------
            -- ASSET INSERT
            --------------------------------------------------------
             ;WITH Numbers AS (
                SELECT TOP (10000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
                FROM sys.objects
            )
            INSERT INTO TBL_INVENTORY
            (
                row_id, quantity,
				--rate, amount, cgst, sgst, igst, ugst,discount, tcs, 
				stock_det2item_master,stock_det2purchase_master,
               -- stock_det2stock_head,stock_det2unitapp_list,tyre_no,cost_center2cost_centres,
				serial_no,inv2tyredet,inv2tyrehead,
                branch2branch, quantity_out, create_date,
                _f_obj,_f_obj_id,_f_row_id,_f_det_row_id
				,
			battery_no,
            battery_size,
           model_no,
            brand_name,
            tyre_size,stock_status2app_list_elm
            )
            SELECT
                NEXT VALUE FOR seq_INVENTORY,
                1,
              --  brd.quantity,
               -- brd.rate,brd.cgst, brd.sgst, brd.igst, brd.ugst, brd.discount, brd.tcs,
                brd.tyre_det2item_master, brd.tyre_det2item_master,
               -- brd.stock_det2stock_head, brd.stock_det2unitapp_list,brd.tyre_no,brd.cost_center2cost_centres,
                brd.serial_no, brd.row_id, @nRowId,@nLoginBranchRowId,0,GETDATE(),'Tyre',1, @nRowId, brd.row_id

			--	,
			--battery_no,
   --         battery_size,
   --        model_no,
   --         brand_name,
   --         tyre_size
   ,brd.tyre_no,brd.tyre_size,brd.model_no,brd.brand_name,brd.tyre_size
   ,@InStock
            FROM TBL_Tyre_Inventory_Detail brd
            INNER JOIN TBL_ITEM_PURCHASE ip   ON ip.row_id = brd.tyre_det2item_master
            INNER JOIN Numbers n   ON n.n <= brd.quantity
            WHERE ip.ITEM_NATURE = @AssetType AND brd.tyre_det2tyre_head = @nRowId;

            --------------------------------------------------------
            -- STOCK BALANCE
            --------------------------------------------------------
            ;WITH ItemBalance AS
            (
                SELECT 
                    inv.stock_det2item_master AS ItemId,
                    inv.branch2branch,
                    SUM(ISNULL(inv.quantity,0)) - SUM(ISNULL(inv.quantity_out,0)) AS BalanceQty
                FROM TBL_INVENTORY inv
                WHERE inv.branch2branch = @nLoginBranchRowId
				and isnull(inv.stock_status2app_list_elm,0)in (0,@InStock)
                  AND inv.stock_det2item_master IN 
                  (
                      SELECT tyre_det2item_master  FROM TBL_Tyre_Inventory_Detail WHERE tyre_det2tyre_head= @nRowId
                  )
                GROUP BY inv.stock_det2item_master, inv.branch2branch
            )
            SELECT 
                ib.ItemId,
                ib.branch2branch,
                ib.BalanceQty,
                ISNULL(ip.min_qty,0) AS MinQty
            INTO #ItemBalance
            FROM ItemBalance ib
            LEFT JOIN TBL_ITEM_PURCHASE ip ON ip.row_id = ib.ItemId;

            --------------------------------------------------------
            -- NEGATIVE STOCK CHECK
            --------------------------------------------------------
            IF EXISTS (SELECT 1 FROM #ItemBalance WHERE BalanceQty < 0)
            BEGIN
                SELECT TOP 1 
                    @ErrMsg = 'Negative stock for Item: ' 
                    + ip.ITEM_NAME + ' | Balance: ' 
                    + CAST(ib.BalanceQty AS VARCHAR)
                FROM #ItemBalance ib
                JOIN TBL_ITEM_PURCHASE ip ON ip.row_id = ib.ItemId
                WHERE ib.BalanceQty < 0;

                THROW 51001, @ErrMsg, 1;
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

  
  DECLARE @sNewTyreNo VARCHAR(20) = ''; 

DECLARE
@DepartmentRowId INT, 
@BranchRowId INT, 
@State INT, 
@TripCategory INT; 

SELECT 
@DepartmentRowId = JSON_VALUE(@sJsonEntity,'$.DepartmentRowId'), 
@BranchRowId = JSON_VALUE(@sJsonEntity, '$.BranchRowId'), 
@State = JSON_VALUE(@sJsonEntity, '$.State'), 
@TripCategory = JSON_VALUE(@sJsonEntity, '$.TripCategory'); 
--@sLhsSaveFailedMsg varchar(500) = ''; --declare @sNewLhsNo varchar(20) = '';

IF @lIsNewEntry = 1 
BEGIN 
EXEC lgt_sp_generate_doc_SeriesNumber 
@DepartmentRowId = @DepartmentRowId,
@BranchRowId = @nLoginBranchRowId,
@State = @State,
@TripCategory = @TripCategory,
@ComponentName = 'TYRE',
@GeneratedSeriesNumber = @sNewTyreNo OUTPUT;

UPDATE TBL_Tyre_Inventory_Head
SET tyre_inv_number = @sNewTyreNo WHERE row_id = @nRowId;
END 
  select row_id from TBL_Tyre_Inventory_Head where row_id = @nRowId;
     
   goto Normal_Exit;  
  
Custom_Error_Exit:  
   throw 50001, @sCustomErrMsg, 0;  
  
Normal_Exit:  
  
end;  
  