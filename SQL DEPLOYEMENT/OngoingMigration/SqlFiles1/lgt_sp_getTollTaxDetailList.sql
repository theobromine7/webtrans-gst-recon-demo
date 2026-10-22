if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getTollTaxDetailList') and type = 'P') ---lgt_sp_getTollTaxDetailList '','','268436333',0,'%'
begin
 drop procedure lgt_sp_getTollTaxDetailList;
end
go

CREATE PROCEDURE lgt_sp_getTollTaxDetailList  
(
    @FromDate datetime,
	@ToDate datetime,
	@nLoginBranch INT , 
    @nLoginUser INT = 0, 
    @sUmbrellaSearchText VARCHAR(30) 	
)

AS    
BEGIN    
    SET NOCOUNT ON;    
    
   SELECT     
    t.row_id,   

    -- tax_type2app_elm (code/text)  
   

    t.reference_no AS 'Reference No',    

    -- vehicle2vehicle_master (code/text)  
   
    ISNULL(v.rto_no, '') AS 'VehicleNo',  

    -- lhs_id2lhs_head (code/text)  
   
   
    ISNULL(lhs.lhs_no, '') AS 'LhsNo',  

    -- trip_id2trip_head (code/text)  
   
    ISNULL(trip.tripid, '') AS 'TripId',  

    t.fastag_date AS 'Fastag Date',    
    ISNULL(t.amount, 0) AS 'Amount',    
    ISNULL(t.place, 0) AS 'Place',    
    ISNULL(a.name, '') AS 'Place',  
    ISNULL(t.remark, '') AS 'Remark',    

    -- status2app_elm (code/text)  
  
    ISNULL(app2.name, '') AS 'Status'
   

FROM dbo.tbl_toll_tax_detail t    

LEFT JOIN tbl_app_list_elm app1 ON app1.row_id = t.tax_type2app_elm    
LEFT JOIN tbl_vehicle_master v ON v.row_id = t.vehicle2vehicle_master    
LEFT JOIN tbl_lhs_head lhs ON lhs.row_id = t.lhs_id2lhs_head    
LEFT JOIN tbl_trip_head trip ON trip.row_id = t.trip_id2trip_head    
LEFT JOIN tbl_app_list_elm app2 ON app2.row_id = t.status2app_elm  
LEFT JOIN tbl_area a ON a.row_id = t.place  

WHERE     
    1 = CASE  
        WHEN t.reference_no LIKE @sUmbrellaSearchText THEN 1  
        WHEN t.remark LIKE @sUmbrellaSearchText THEN 1  
        ELSE 0  
    END  

  

  AND (ISNULL(NULLIF(@FromDate, ''), NULL) IS NULL OR t.create_date >= CAST(@FromDate AS DATE))
  AND 
  (ISNULL(NULLIF(@ToDate, ''), NULL) IS NULL OR t.create_date <= CAST(@ToDate AS DATE))
    ORDER BY t.row_id DESC;    
END;  

