

--EXEC lgt_sp_getViewListForTyreInventory @sUmbrellaSearchText = NULL
-- EXEC lgt_sp_getViewListForTyreInventory @sUmbrellaSearchText = ''
--EXEC lgt_sp_getViewListForTyreInventory 
--   --  @FromDate='2025-11-14',
--    -- @ToDate='2025-11-21',
--     @nLoginBranch=268436333,  
--     @nLoginUser = 268435552,
--     @sUmbrellaSearchText = '%%'

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getViewListForTyreInventory') and type = 'P')
begin
 drop procedure lgt_sp_getViewListForTyreInventory;
end
go

CREATE PROCEDURE lgt_sp_getViewListForTyreInventory 
(
    @FromDate datetime,
	@ToDate datetime,
	@nLoginUser INT,	 
    @nLoginBranch INT = 0, 
    @sUmbrellaSearchText VARCHAR(30),
	 @TabChoice VARCHAR(50) = NULL
)

AS
BEGIN
    SELECT
	   TI.row_id,
	   --isnull(TI.tyre_id,'') AS 'tyre Id',
	   --isnull(TI.tyre_size, '') AS    'Tyre Size', 
	   isnull(TI.tyre_inv_number,'') AS 'Tyre Inventory Number',
       isnull(TD.model_no,'') AS Model,
	   isnull(TD.brand_name,'') AS Brand,
	   isnull(TI.invoice_no,'') AS 'Invoice No',
	   isnull(TI.invoice_date,'') AS 'Invoice Date',
	   --isnull(bc.cust_name,'') AS manufacturer,	  
	   isnull((select name from tbl_area with(nolock) where row_id = TI.warehouse_location),'')  as 'Warehouse location'                                 
                               
  	 from TBL_Tyre_Inventory_Head TI  
	   
	   LEFT JOIN TBL_Tyre_Inventory_Detail TD on TD.tyre_det2tyre_head =TI.row_id
  

WHERE 
(
            (@TabChoice = 'Closed' AND TI.IsFinal = 1)
            OR 
            (@TabChoice = 'Open' AND ISNULL(TI.IsFinal,0) <> 1)
        )
		 And 
		 (
		@sUmbrellaSearchText IS NULL 
		OR LTRIM(RTRIM(@sUmbrellaSearchText)) = ''
		OR TI.tyre_inv_number LIKE '%' + LTRIM(RTRIM(@sUmbrellaSearchText)) + '%'
		)
		AND

		 (@FromDate IS NULL 
        OR TI.create_date >= @FromDate)

		AND (@ToDate IS NULL 
        OR TI.create_date < DATEADD(DAY, 1, @ToDate))

    
  AND  TI.create_user = @nLoginUser
 --AND  TI.create_date >= CAST(@FromDate AS DATE)
 --AND  TI.create_date <  DATEADD(DAY, 1, CAST(@ToDate AS DATE))
       
    ORDER BY TI.row_id DESC;
	
    PRINT('Data fetched')
END

