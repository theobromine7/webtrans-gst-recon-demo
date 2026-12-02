if exists(select 1 from sys.objects where lower(name) = lower('USP_PRCMPL_UpdateVehicleGps_ByRtoNo') and type = 'P')
begin
   drop procedure USP_PRCMPL_UpdateVehicleGps_ByRtoNo;
end

go
create PROCEDURE dbo.USP_PRCMPL_UpdateVehicleGps_ByRtoNo  
 @rto_no VARCHAR(30),   
 @gps_latitude VARCHAR(100) = NULL,    
 @gps_longitude VARCHAR(100) = NULL
 AS BEGIN     SET NOCOUNT ON; 
 UPDATE dbo.tbl_vehicle_master    
 SET gps_latitude = @gps_latitude,      
gps_longitude = @gps_longitude 
WHERE REPLACE(UPPER(LTRIM(RTRIM(rto_no))), ' ', '') = 
REPLACE(UPPER(LTRIM(RTRIM(@rto_no))), ' ', '');   
SELECT @@ROWCOUNT AS rows_affected;
END 

