
--EXEC lgt_sp_getViewListForBattery @sUmbrellaSearchText = NULL
-- EXEC lgt_sp_getViewListForBattery @sUmbrellaSearchText = ''
--  EXEC lgt_sp_getViewListForBattery 268436333,268435552,'%%','Open'
-- EXEC lgt_sp_getViewListForBattery '2025-11-19','2025-11-26',268436333,268435552,'%%'


if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getViewListForBattery') and type = 'P')
begin
 drop procedure lgt_sp_getViewListForBattery;
end
go

CREATE PROCEDURE lgt_sp_getViewListForBattery 
(   
    @FromDate datetime,
	@ToDate datetime,
	@nLoginBranch INT , 
    @nLoginUser INT = 0, 
    @sUmbrellaSearchText VARCHAR(30),
	 @TabChoice varchar(50) 
)

AS
BEGIN
    SELECT
	   BH.row_id,
	   isnull(BH.battery_id,'') AS 'Battery Id',	   
	   isnull(BD.model_no,'') AS 'Model',
	   isnull(BD.brand_name,'') AS 'Brand',
	   isnull(BD.battery_size,'') AS 'Battery Size',
	   isnull(BD.capacityAh,'') AS 'Battery CapacityAh',
	   isnull(BD.manufacture_date,'') AS 'MFG Date',
	   isnull(BD.[expiry_date],'') AS 'EXPDate',
	   isnull(BH.invoice_no,'') AS 'Invoice No',
	   isnull(BH.invoice_date,'') AS 'Invoice Date',
	   --isnull(bc.cust_name,'') AS manufacturer,	  
	   --(select name from tbl_area with(nolock) where row_id = BH.warehouse_location)  as 'Warehouse location'	                                        
         isnull(B.branch_name,'') as 'Branch'                         
  	from TBL_Battery_Head BH  
	   
	   LEFT JOIN TBL_Battery_Detail BD on BD.battery_det2battery_head =BH.row_id
	   LEFT JOIN tbl_branch B with (nolock) on BH.warehouse_location = B.row_id

 WHERE 
(
            (@TabChoice = 'Closed' AND BH.IsFinal = 1)
            OR 
            (@TabChoice = 'Open' AND ISNULL(BH.IsFinal,0) <> 1)
        )
	 And 
		 (
		@sUmbrellaSearchText IS NULL 
		OR LTRIM(RTRIM(@sUmbrellaSearchText)) = ''
		OR BH.battery_id LIKE '%' + LTRIM(RTRIM(@sUmbrellaSearchText)) + '%'
		)

	 AND 
	 BH.createdby_branch = @nLoginBranch
		
       AND (@FromDate IS NULL 
        OR BH.create_date >= @FromDate)

		AND (@ToDate IS NULL 
        OR BH.create_date < DATEADD(DAY, 1, @ToDate))


       
    ORDER BY BH.row_id DESC;
	
    PRINT('Data fetched')
END

