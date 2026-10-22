  -- lgt_sp_selectvehicleForTripExpense 500,'%','%%','',268436333
CREATE PROCEDURE [dbo].[lgt_sp_selectvehicleForTripExpense]   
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
  
    -- Validate input  
    IF @nTopRows <= 0  
    BEGIN  
       set @nTopRows =500  
    END;  
    -- Fetch the top rows with vehicle details  
    SELECT TOP (@nTopRows)                      
        vm.row_id AS Code,   
        vm.rto_no AS Text,
		th.row_id Trip_Code,
		th.tripid Trip_Text,
        vt.type_id AS VehicleType_Text,  
          vt.row_id AS VehicleType_Code,  
  
        bt.cust_name AS VehicleVendor_Text,  
          bt.row_id AS VehicleVendor_Code  
  
    FROM   
        TBL_VEHICLE_MASTER vm  
    LEFT JOIN   
        TBL_VEHICLE_TYPE vt   
        ON vm.vehicle2vehicle_type = vt.row_id  
    LEFT JOIN   
        TBL_BUS_CUST bt   
        ON vm.veh_vendor2account = bt.row_id  
		LEFT JOIN   
        TBL_TRIP_HEAD th   
        ON vm.row_id = th.trip_vehicle2vehicle  
    WHERE           
        vm.rto_no LIKE '%' + @sUserSearchText + '%'  
        --AND   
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