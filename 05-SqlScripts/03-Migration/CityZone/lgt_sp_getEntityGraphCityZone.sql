 if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphCityZone') and type = 'P')
begin
 drop procedure lgt_sp_getEntityGraphCityZone;
end
go 
-- lgt_sp_getEntityGraphCityZone  2022  
Create PROCEDURE lgt_sp_getEntityGraphCityZone  
(  
    @nEntityRowId INT   
)  
  
AS  
BEGIN  
SET NOCOUNT ON;   

select   
 ctyh.row_id,  
 ctyh.Title,
 ctyh.customer2bus_cust as Customer_Code,
 (Select cust_name from tbl_bus_cust where row_id = ctyh.customer2bus_cust) as Customer_Text
 from tbl_city_zone_head ctyh 
 where ctyh.row_id = @nEntityRowId

select
  ctyd.row_id,
  ctyd.city_zone2city_zone_head,
  ctyd.city2city as City_Code,
  (select city_name  from TBL_CITY where row_id = ctyd.city2city  ) as City_Text
 from tbl_city_zone_details  ctyd 
 Where ctyd.city_zone2city_zone_head = @nEntityRowId
  
 SET NOCOUNT OFF;  
END;  
