IF EXISTS(
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_Get_MinimumStockParts')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE dbo.lgt_sp_Get_MinimumStockParts;
END
GO

CREATE PROCEDURE dbo.lgt_sp_Get_MinimumStockParts  -- lgt_sp_Get_MinimumStockParts 0,0
(
    @nLoginBranch INT = 0,
    @nLoginUser   INT = 0
)
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH StockBalance AS
    (
        SELECT
            SB.Item2Item_purchase AS PartRowId,
            SUM(ISNULL(SB.quantity, 0)) AS InStock
        FROM dbo.TBL_INVENTORY_STOCKBALANCE SB WITH (NOLOCK)

        -- Add branch condition here after confirming the branch column:
        -- WHERE @nLoginBranch = 0
        --    OR SB.branch2branch_master = @nLoginBranch

        GROUP BY SB.Item2Item_purchase
    )
    SELECT
        ISNULL(P.Part_no, '') AS [Part Number],
        ISNULL(P.ITEM_NAME, '') AS [Part Name],
        ISNULL(P.min_qty, 0) AS [Minimum Stock],
        ISNULL(S.InStock, 0) AS [InStock]
    FROM dbo.TBL_ITEM_PURCHASE P WITH (NOLOCK)
    LEFT JOIN StockBalance S
        ON S.PartRowId = P.ROW_ID
    WHERE ISNULL(P.min_qty, 0) > 0
      AND ISNULL(S.InStock, 0) <= ISNULL(P.min_qty, 0)
    ORDER BY
        ISNULL(S.InStock, 0) ASC,
        P.Part_no ASC;
END
GO