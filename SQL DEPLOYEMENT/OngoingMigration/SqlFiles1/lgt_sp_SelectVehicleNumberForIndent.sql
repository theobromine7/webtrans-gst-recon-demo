

IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectVehicleNumberForIndent') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectVehicleNumberForIndent;
END;
GO

CREATE PROCEDURE [dbo].[lgt_sp_SelectVehicleNumberForIndent] 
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

    ---- Validate input
    --IF @nTopRows <= 0
    --BEGIN
    --    THROW 50001, 'Invalid value for @nTopRows. It must be greater than 0.', 1;
    --END;
    -- Fetch the top rows with vehicle details
    SELECT TOP (2000)                    
        vm.row_id AS Code, 
        vm.rto_no AS Text, 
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
    WHERE         
        vm.rto_no LIKE '%' + @sUserSearchText + '%'
        AND 
        (bt.bc_type2app_elm = 268435514 OR bt.bc_type2app_elm IS NULL)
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
GO
--exec lgt_sp_SelectVehicleNumber
--  @nTopRows  = 10,                    
--    @sUserSearchText  = '%%',                    
--    @sUmbrellaSearchText  = '%%',                    
--    @sExcludeRowIds = 0,               
--    @sLoginBranchRowId  = 0  
--	select * from s_combo_dialog_config where id='SelectVehicleRtoNumberForLhs'