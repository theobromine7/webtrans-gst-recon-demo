IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_Grnlist') AND type = 'P'  --lgt_sp_Grnlist '','','268436333',0,'%',0
)
BEGIN
    DROP PROCEDURE lgt_sp_Grnlist;
END
GO

CREATE PROCEDURE lgt_sp_Grnlist
 @FromDate DATE ,                                                                                                                      
 @ToDate DATE, 
 @nLoginBranch INT , 
 @nLoginUser INT = 0, 
 @sUmbrellaSearchText VARCHAR(30),  
 @lIsShowOpenGrnList BIT  
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        GH.row_id,
        ISNULL(GH.grn_no, '') AS [GRN Id],
        GH.row_id2po_head AS PoNumber_Code,
        ISNULL(PO.po_number, '') AS PoNumber,
        ISNULL(GH.grn_date, '') AS [GRN Date],
        ISNULL(BC.cust_name, '') AS PartyName,
        ISNULL(GH.total_amount, 0) + ISNULL(GH.Rounding_amount, 0) AS Amount,
        ISNULL(ST.name, 'New') AS GRNStatus
    FROM TBL_GRN_HEAD GH
    LEFT JOIN TBL_BUS_CUST BC ON BC.row_id = GH.stock2bus_cust
    LEFT JOIN TBL_APP_LIST_ELM ST ON ST.row_id = GH.stock_status2app_list_elm
    LEFT JOIN TBL_PURCHASE_ORDER_HEAD PO WITH (NOLOCK) ON PO.row_id = GH.row_id2po_head
    WHERE 
       1 = CASE  
            WHEN GH.grn_no LIKE @sUmbrellaSearchText THEN 1  
            WHEN BC.cust_name LIKE @sUmbrellaSearchText THEN 1  
            ELSE 0  
        END
		and GH.stock2createdbranch=@nLoginBranch
		AND ( ISNULL(NULLIF(@FromDate, ''), '') = '' OR GH.grn_date >= CAST(@FromDate AS DATE))
AND (ISNULL(NULLIF(@ToDate, ''), '') = '' OR GH.grn_date < DATEADD(DAY, 1, CAST(@ToDate AS DATE)))

  AND (
            (@lIsShowOpenGrnList = 1 AND GH.IsFinal = 0) OR
            (@lIsShowOpenGrnList = 0 AND GH.IsFinal = 1) OR
            (@lIsShowOpenGrnList IS NULL)
        )

    ORDER BY GH.row_id DESC;
END
GO
