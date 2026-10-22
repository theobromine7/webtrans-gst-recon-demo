IF EXISTS (
    SELECT 1 
    FROM sys.procedures 
    WHERE name = 'lgt_sp_inventory_report_list'
)
BEGIN
    DROP PROCEDURE dbo.lgt_sp_inventory_report_list;
END
GO

CREATE PROCEDURE lgt_sp_inventory_report_list       
(       
    @nLoginBranch INT,      
    @nLoginUser INT,     
    @sItemSearch VARCHAR(100) = NULL,    
    @sUmbrellaSearchText VARCHAR(30) = NULL,      
    @lIsShowOpenReceiptList BIT = NULL,    
    @sCategorySearch VARCHAR(100) = NULL,    
    @sPartnumberSearch VARCHAR(100) = NULL,    
    @sStockStatus VARCHAR(20) = NULL    
)    
AS    
BEGIN    

    SELECT TOP 1000    
        ISNULL(ip.Part_no, '')           AS [Part Number],    
        ISNULL(cm.category_name, '')     AS [Category Name],    
        ISNULL(ip.ITEM_NAME, '')         AS [Part Description],    
        ISNULL(stat.name, '')            AS [Stock Status],    
        SUM(ISNULL(it.quantity, 0))      AS [Quantity In Stocks]   
  
    FROM TBL_INVENTORY_STOCKBALANCE it     
    LEFT JOIN TBL_ITEM_PURCHASE ip 
        ON it.Item2Item_purchase = ip.ROW_ID    
    LEFT JOIN TBL_CATEGORY_MASTER cm 
        ON ip.ITEM_CATEGORY_ID = cm.row_id    
    LEFT JOIN TBL_APP_LIST_ELM stat 
        ON it.status2app_elm = stat.row_id    
   
    WHERE    
        (@sCategorySearch IS NULL OR @sCategorySearch = ''   
            OR cm.category_name LIKE '%' + @sCategorySearch + '%')    
        AND (@sPartnumberSearch IS NULL OR @sPartnumberSearch = ''   
            OR ip.Part_no LIKE '%' + @sPartnumberSearch + '%')    
        AND (@sItemSearch IS NULL OR @sItemSearch = ''   
            OR ip.ITEM_NAME LIKE '%' + @sItemSearch + '%')    
        AND (@sUmbrellaSearchText IS NULL 
             OR CAST(it.quantity AS VARCHAR(20)) 
                LIKE '%' + @sUmbrellaSearchText + '%')    
    AND (
                @sStockStatus IS NULL 
                OR @sStockStatus = ''
                OR stat.elm_ref = @sStockStatus
            )
    GROUP BY  
        ip.Part_no,
        cm.category_name,    
        ip.ITEM_NAME,
        stat.name    
  
    --HAVING    
    --    (  
    --        @sStockStatus IS NULL    
    --        OR (@sStockStatus = 'IN_STOCK'     AND SUM(it.quantity) > 4)    
    --        OR (@sStockStatus = 'LOW_STOCK'    AND SUM(it.quantity) BETWEEN 1 AND 2)    
    --        OR (@sStockStatus = 'OUT_OF_STOCK' AND SUM(it.quantity) = 0)    
    --    );    

END;
GO
