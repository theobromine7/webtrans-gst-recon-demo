
if exists(select 1 from sys.objects where lower(name) = lower('SP_GetTripDetailsByLhsNo') and type = 'P')
begin
   drop procedure SP_GetTripDetailsByLhsNo;
end

go   
CREATE PROCEDURE SP_GetTripDetailsByLhsNo --SP_GetTripDetailsByLhsNo 'VJB2202346' select * from TBL_LHS_HEAD where lhs_no='VJB2202346' select * from TBL_Branch    
    @LhsNo VARCHAR(50)    
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    SELECT     
        lhs.driver_contact as tel,    
  concat(SRC.latitude,',',SRC.longitude) as src,     
  concat(dest.latitude,',',dest.longitude) as dest,    
  SRC.branch_name as srcname,    
  dest.branch_name as destname,     
        veh.rto_no as truck_number,    
   lhs.lhs_no as invoice ,    
    '' as eta_hrs    
    FROM TBL_LHS_HEAD lhs inner join    
 TBL_VEHICLE_MASTER veh with (nolock) on veh.row_id=lhs.veh_no2vehicle_master inner join    
 TBL_BRANCH SRC with (nolock) on SRC.row_id=lhs.lhs_org_br2branch inner join    
 TBL_BRANCH dest with (nolock) on dest.row_id=lhs.lhs_final_br2branch    
    WHERE lhs.lhs_no = @LhsNo;    
END;

