 if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphRegionMaster') and type = 'P')
begin
 drop procedure lgt_sp_getEntityGraphRegionMaster;
end
go 
-- lgt_sp_getEntityGraphCityZone  2014  
Create PROCEDURE lgt_sp_getEntityGraphRegionMaster  
(  
    @nEntityRowId INT   
)  
  
AS  
BEGIN  
SET NOCOUNT ON;   

select   
 Rnh.row_id,  
 Rnh.Title,
 Rnh.customer2bus_cust as Customer_Code,
 (Select cust_name from tbl_bus_cust where row_id = Rnh.customer2bus_cust) as Customer_Text
 from tbl_region_head  Rnh 
 where Rnh.row_id = @nEntityRowId

select
  Rnd.row_id,
  Rnd.region_id2region_head,
  Rnd.state2State as State_Code,
  (select state_name  from TBL_STATE where row_id = Rnd.state2State  ) as State_text
 from tbl_region_details  Rnd 
 Where Rnd.region_id2region_head = @nEntityRowId
  
 SET NOCOUNT OFF;  
END;  
