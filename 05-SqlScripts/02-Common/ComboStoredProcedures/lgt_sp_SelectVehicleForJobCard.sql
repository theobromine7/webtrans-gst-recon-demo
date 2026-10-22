
  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectVehicleForJobCard' and type = 'P')
begin
   drop procedure lgt_sp_SelectVehicleForJobCard;
end

go

  -- lgt_sp_SelectVehicleForJobCard 500,'%','%%','',268436333
  
  -- lgt_sp_SelectVehicleForJobCard 500,'%','%%','',268436333  
CREATE PROCEDURE [dbo].[lgt_sp_SelectVehicleForJobCard]     
(    
    @nTopRows INT = 10,                        
    @sUserSearchText VARCHAR(30) = '',                        
    @sUmbrellaSearchText VARCHAR(30) = '',                        
    @sExcludeRowIds VARCHAR(2000) = NULL,                   
    @sLoginBranchRowId INT = 0                 
)                        
AS                            
BEGIN TRY        
    -- Declare error handling variables    
    DECLARE @sErrMsg NVARCHAR(1000),     
            @nErrServ SMALLINT,     
            @nErrState SMALLINT;    
    DECLARE @VehCategories INT = dbo.rwf_fn_getAppListElmRowId('VEHICLE_CATEGORY','HORSE');
    -- Validate input    
    IF @nTopRows <= 0    
    BEGIN    
       set @nTopRows =500    
    END;    
    -- Fetch the top rows with vehicle details    
    SELECT TOP (@nTopRows)                        
        vm.row_id AS Code,     
        vm.rto_no AS Text,     
        vt.type_id AS VehicleType_Text,    
        vt.row_id AS VehicleType_Code,    
        vm.row_id AS VehicleModel_Code,     
        vm.model AS VehicleModel_Text,   
   vm.veh_owner2contact AS Customer_Code,     
         bc.cust_name AS Customer_Text,    
  -- vm.veh_trailerno2app_elm AS TrailerNo_Code,     
        -- vm.rto_no AS TrailerNo_Text,  
    case   
          --  when vm.veh_category2app_elm = 999539080 then   
          --  (select top 1 rto_no from TBL_VEHICLE_MASTER where row_id= vm.veh_trailerno2app_elm)  
     when vm.veh_category2app_elm =@VehCategories then     
            (select top 1 rto_no from TBL_VEHICLE_MASTER where row_id= vm.veh_trailerno2app_elm)    
            
            else null  
        End as TrailerNo_Text,  
  
        case   
             when vm.veh_category2app_elm =@VehCategories   
            then vm.veh_trailerno2app_elm    
            else null    
        End as TrailerNo_Code,  
        bt.cust_name AS VehicleVendor_Text,    
        bt.row_id AS VehicleVendor_Code    
    
    FROM     
        TBL_VEHICLE_MASTER vm    
    LEFT JOIN     
        TBL_VEHICLE_TYPE vt     
        ON vm.vehicle2vehicle_type = vt.row_id    
  LEFT JOIN TBL_BUS_CUST bc  
    ON vm.veh_owner2contact = bc.row_id  
    LEFT JOIN     
        TBL_BUS_CUST bt     
        ON vm.veh_vendor2account = bt.row_id    
    WHERE             
        vm.rto_no LIKE '%' + @sUserSearchText + '%'    
      --  And vm.veh_category2app_elm IN (select row_id from TBL_APP_LIST_ELM where elm_ref in('HORSE','REGID_BODY','TANKER'))            
        --(bt.bc_type2app_elm = 268435514 OR bt.bc_type2app_elm IS NULL)    
        AND     
        (vm.row_id NOT IN (SELECT value FROM STRING_SPLIT(@sExcludeRowIds, ',')) OR @sExcludeRowIds IS NULL)    
    ORDER BY     
        vm.rto_no;    
END TRY                            
BEGIN CATCH                             
    -- Handle errors    
    SELECT @sErrMsg = ERROR_MESSAGE(),     
           @nErrServ = ERROR_SEVERITY(),     
           @nErrState = ERROR_STATE();    
    THROW @nErrServ, @sErrMsg, @nErrState;    
END CATCH; 