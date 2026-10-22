  -- lgt_sp_SelectTrailerNumber 100,'%','%%','',268436333
CREATE OR Alter PROCEDURE lgt_sp_SelectTrailerNumber   
(  
    @nTopRows INT = 10,                      
    @sUserSearchText VARCHAR(30) = '',                      
    @sUmbrellAsearchText VARCHAR(30) = '',                      
    @sExcludeRowIds VARCHAR(2000) = NULL,                 
    @sLoginBranchRowId INT = 0               
)                      
As                          
BEGIN TRY      
    -- Declare error handling variables  
    DECLARE @sErrMsg NVARCHAR(1000),   
            @nErrServ SMALLINT,   
            @nErrState SMALLINT;  
  DECLARE @VehCategories INT = dbo.rwf_fn_getAppListElmRowId('VEHICLE_CATEGORY','TRAILER'); 
    -- Validate input  
    IF @nTopRows <= 0  
    BEGIN  
       set @nTopRows =500  
    END;  
    -- Fetch the top rows with vehicle details  
    Select top (@nTopRows)                      
        vm.row_id As Code,   
        vm.rto_no As Text,
		vt.carry_capacity   AS VehicleCapacity_Text,
        vt.row_id AS VehicleCapacity_Code
    from   
        TBL_VEHICLE_MAsTER vm   
		left join TBL_VEHICLE_TYPE vt
        On vt.row_id = vm.vehicle2vehicle_type
    Where           
        vm.rto_no LIKE '%' + @sUserSearchText + '%'  
	--	And vm.veh_category2app_elm IN (999539080) 
        And   
        (vm.row_id NOT IN (SELECT value from STRING_SPLIT(@sExcludeRowIds, ',')) OR @sExcludeRowIds IS NULL)  
    Order By   
        vm.rto_no;  
END TRY                          
BEGIN CATCH                           
    -- Handle errors  
    SELECT @sErrMsg = ERROR_MESSAGE(),   
           @nErrServ = ERROR_SEVERITY(),   
           @nErrState = ERROR_STATE();  
    THROW @nErrServ, @sErrMsg, @nErrState;  
END CATCH;  