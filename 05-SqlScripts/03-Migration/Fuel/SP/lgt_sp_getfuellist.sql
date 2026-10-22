

IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_getfuellist' AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getfuellist;
END
GO

CREATE PROCEDURE [dbo].[lgt_sp_getfuellist]  
 -- @FromDate DATE ,                                                                                                                      
  --@ToDate DATE, 
   @nLoginBranch INT = 0, 
   @nLoginUser INT = 0, 
   @sUmbrellaSearchText VARCHAR(30),  
   @lIsShowOpenReceiptList BIT   
AS  
BEGIN  
    

    SET NOCOUNT ON;

    SELECT TOP 1000
        a.row_id AS RowId 
        --,isnull(a.fuel_id,'') AS FuelId 
		,isnull( vm.rto_no ,'') as [Vehicle]
		,isnull( a.openodo_meter ,'') as [Odometer Opening]
		,isnull( a.closedoldodo_meter ,'') as [Odometer Closing]		
		,isnull((select name from TBL_APP_LIST_ELM al where al.row_id=a.fuel_type2app_elm),'') as [FuelType]
		,isnull((select cust_name from TBL_BUS_CUST vd where vd.row_id=a.vendor2bus_cust),'') as [vendor]
		,isnull(pt.name,'') as [Payment Type]
       -- FORMAT(a.billdate, 'dd/MM/yyyy') AS CreateDate, 
        --a.total_inv_rec_amt AS TotalAmount,
        --isnull(c.name,'') AS PaymentMode, 
      --  d.cust_name AS BillingParty
	 , isnull(a.liter,0) as [Liter]
	  ,isnull(a.rate,0) as [Rate]
	  ,isnull(a.total_amount,0) as [Total Amount]
    FROM 
        tbl_fuel_details a
    LEFT JOIN 
        TBL_VEHICLE_MASTER vm ON ISNULL(a.vehicle2vehicle, 0) = vm.row_id
		
    LEFT JOIN 
        TBL_APP_LIST_ELM  pt ON ISNULL(a.payment_method2app_elm, 0) = pt.row_id
    --WHERE 
    --    1 = CASE  
    --        WHEN a.fuel_id LIKE @sUmbrellaSearchText THEN 1  
    --        WHEN vm.rto_no LIKE @sUmbrellaSearchText THEN 1  
    --        ELSE 0  
    --    END
	WHERE 
(
    a.fuel_id LIKE '%' + @sUmbrellaSearchText + '%'
    OR vm.rto_no LIKE '%' + @sUmbrellaSearchText + '%'
    OR vm.rto_no LIKE '%' + @sUmbrellaSearchText
)


		ORDER BY a.row_id DESC;

--AND (ISNULL(NULLIF(@FromDate, ''), NULL) IS NULL OR a.billdate >= CAST(@FromDate AS DATE))
--  AND 
--  (ISNULL(NULLIF(@ToDate, ''), NULL) IS NULL OR a.billdate <= CAST(@ToDate AS DATE))
--    ORDER BY 
--        a.billdate DESC;
END;
