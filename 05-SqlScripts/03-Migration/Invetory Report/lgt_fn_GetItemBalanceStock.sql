CREATE OR ALTER FUNCTION dbo.lgt_fn_GetItemBalanceStock
(
    @ItemId INT,
    @BranchId INT
)
RETURNS FLOAT
AS
BEGIN
    DECLARE @balanceQty FLOAT;

    SELECT @balanceQty = 
        ISNULL(SUM(quantity),0) - ISNULL(SUM(quantity_out),0)
    FROM TBL_INVENTORY
    WHERE stock_det2item_master = @ItemId
      AND branch2branch = @BranchId;

    RETURN ISNULL(@balanceQty,0);
END;
GO




--select * from TBL_INVENTORY where _f_row_id=268437844
--select  quantity,quantity_out,* from TBL_INVENTORY where stock_det2purchase_master=2050 and branch2branch=268436333
--select  quantity,quantity_out,* from TBL_INVENTORY where stock_det2purchase_master=2056 and branch2branch=268436333
--select * from TBL_INVENTORY_STOCKBALANCE where  Item2Item_purchase=2056 and branch2branch=268436333



