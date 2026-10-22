                     
  if exists(select 1 from sys.objects where lower(name) = lower('USP_Updatelrhead') and type = 'P')
begin
   drop procedure USP_Updatelrhead;
end

go                                         
create PROCEDURE [dbo].[USP_Updatelrhead]                       
 -- Add the parameters for the stored procedure here                          
 @device_no varchar(100) NULL,                            
 @lon varchar(100) NULL,                          
 @lat varchar(100) NULL,                          
 @location varchar(100) NULL,                          
 @Datetime datetime                          
AS                          
BEGIN                          
 -- SET NOCOUNT ON added to prevent extra result sets from                          
 -- interfering with SELECT statements.                          
 SET NOCOUNT ON;          
       
      
      
   set @location=Replace(@location, '#', '')                           
 declare @sDeviceType varchar(50), @nDeviceRowId int, @nVehicleRowId int;                        
 --select top 1 @nDeviceRowId=a.row_id, @sDeviceType=b.name, @nVehicleRowId=vehicle_number       
 --from  TBL_GPS_DEVICE_MST a  with(nolock)  
 --, TBL_APP_LIST_ELM b  with(nolock)        
 --where a.device_type2app_elm = b.row_id and a.device_no = @device_no        
                       
 --if (isnull(@nVehicleRowId,0) <=0)      
 --Begin      
  select @nVehicleRowId=row_id from TBL_VEHICLE_MASTER  with(nolock)  where rto_no =@device_no      
 --End                       
        
update f set f.gps_longitude =@lon  ,f.gps_latitude =@lat, f.gps_location =@location                        
      , f.gps_datetime =@Datetime, f.location_source=@sDeviceType    , 
	  f.Tracking_Source='GPS'            
from tbl_lhs_head a  with(nolock)            
    join TBL_VEHICLE_MASTER b  with(nolock)  on a.veh_no2vehicle_master = b.row_id          
 join tbl_lhs_det d  with(nolock)  on  a.row_id = d.lhs_det2lhs_head              
 join tbl_lr_head f on d.row_id2lr_head = f.row_id          
where b.row_id =@nVehicleRowId   and lhs_status2app_elm <> 999539001 and lhs_status2app_elm <> 268435500 and lhs_status2app_elm <> 999436001 and lr_ops_status2app_elm <> 268435477                   
         
  update a set               
 gps_latitude = @lat,                      
 gps_longitude = @lon,                      
 Tracking_Source ='GPS',       
 First_Location = isnull(First_Location,@location),              
 First_Location_Date = isnull(First_Location_Date,getdate()),              
 Last_Location  = @location,              
 Last_Location_Date = @Datetime              
 from tbl_lhs_head a           
      inner join TBL_VEHICLE_MASTER b  with(nolock)  on a.veh_no2vehicle_master = b.row_id          
         
Where b.row_id =@nVehicleRowId     and lhs_status2app_elm <> 999539001 and lhs_status2app_elm <> 268435500 and lhs_status2app_elm <> 999436001         
              
    update f set  f.gps_longitude =@lon        
 ,f.gps_latitude =@lat      
 , f.gps_location =@location                        
      , f.gps_datetime =@Datetime      
   , f.location_source=@sDeviceType          
   , f.Tracking_Source='GPS'          
   -- 202304261800 as per discussion with alim sir lhs_no update on lhs create and clear on lhs deliver      
--   ,f.lhs_no=   isnull((select top 1 a.lhs_no from tbl_lhs_head a   with(nolock)        
--      inner join TBL_VEHICLE_MASTER b  with(nolock)  on a.veh_no2vehicle_master = b.row_id        
--Where b.row_id =@nVehicleRowId     and a.lhs_status2app_elm <> 268435500 ),'')      
      
      
 from TBL_VEHICLE_MASTER f        
         
Where f.row_id =@nVehicleRowId  ;      
-----------------------------------update milestone from giofence-------------------------------------------------                   
    declare @lhsrowid int;      
      
select top 1 @lhsrowid=a.row_id 
from tbl_lhs_head a           
      inner join TBL_VEHICLE_MASTER b 
	  with(nolock)  on a.veh_no2vehicle_master = b.row_id          
Where b.row_id =@nVehicleRowId    
and lhs_status2app_elm <> 999539001 and lhs_status2app_elm <> 268435500 
and lhs_status2app_elm <> 999436001   
order by a.row_id desc;      
 insert into Tbl_GiofenceMilestone_log   ([device_no],  [lon],  [lat],  [location],  [Datetime]   ,  EntryDatetime,VehLhsNo  )      
     select @device_no,  @lon,  @lat,  @location,  @Datetime,getdate() ,@lhsrowid      
    
END 