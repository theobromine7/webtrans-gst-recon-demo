IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE OBJECT_ID = OBJECT_ID(N'[dbo].[lgt_sp_getLHSWithoutLAR]') 
    AND TYPE = N'P'
)
BEGIN
    DROP PROCEDURE [dbo].[lgt_sp_getLHSWithoutLAR];
END
GO
--select * from tbl_lhs_head where row_id=268727999
--select * from tbl_lhs_det where lhs_det2lhs_head=268727999
--select * from tbl_gdm_head where row_id=271797331
-- Example Execution:
-- EXEC lgt_sp_getLHSWithoutLAR @nLoginBranch = 268437317, @nLoginUser = -1, @sUmbrellaSearchText = '%%', @lIsShowOpenReceiptList = 1;

CREATE PROCEDURE [dbo].[lgt_sp_getLHSWithoutLAR]
    @nLoginBranch INT = 0,
    @nLoginUser INT = 0,
    @sUmbrellaSearchText VARCHAR(30),
    @lIsShowOpenReceiptList BIT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 1000
        a.row_id AS RowId,
        a.lhs_no AS LHSNumber,
      a.lhs_veh_vendor2bus_cust ,
	  bc.cust_name as BillingParty,
        a.FlightNo AS FlightNumber,
        a.driver_name AS DriverName,
		a.veh_no2vehicle_master,
       vt.type_id AS vehicletype,
		vm.rto_no as VehicleNo

    FROM tbl_lhs_head a
	left join TBL_VEHICLE_MASTER vm on  vm.row_id=a.veh_no2vehicle_master
	left join TBL_VEHICLE_TYPE vt on  vt.row_id=a.lhs_veh_type2vehicle_type
	left join TBL_BUS_CUST bc on  bc.row_id=a.lhs_veh_vendor2bus_cust

    WHERE a.row_id NOT IN (
        SELECT lar_lhs2lhs_head 
        FROM tbl_lar_head 
        WHERE lar_lhs2lhs_head IS NOT NULL
    )
	and a.lhs_final_br2branch =@nLoginBranch
    AND 1 = CASE
        WHEN a.lhs_no LIKE @sUmbrellaSearchText THEN 1
        WHEN a.FlightNo LIKE @sUmbrellaSearchText THEN 1
       when bc.cust_name like @sUmbrellaSearchText then 1
        ELSE 0
    END
    ORDER BY a.row_id DESC;

	----------------------------------------
    -- 2. Result Set 2: LHS with LAR (Open/Closed Tab)
    ----------------------------------------
    SELECT TOP 1000
       lar.row_id as RowID,
        a.lhs_no AS LHSNumber,
        a.FlightNo AS FlightNumber,
        bc.cust_name AS BillingParty,
        lar.row_id AS LarId,
        lar.lar_numer AS LarNumber,
         isnull((select name from TBL_APP_LIST_ELM where row_id=lar.lar_state2app_elm),'') AS LarStatus,
        vt.type_id AS vehicletype,
        vm.rto_no AS VehicleNo
    FROM tbl_lhs_head a
    INNER JOIN tbl_lar_head lar ON lar.lar_lhs2lhs_head = a.row_id
    LEFT JOIN TBL_VEHICLE_MASTER vm ON vm.row_id = a.veh_no2vehicle_master
    LEFT JOIN TBL_VEHICLE_TYPE vt ON vt.row_id = a.lhs_veh_type2vehicle_type
    LEFT JOIN TBL_BUS_CUST bc ON bc.row_id = a.lhs_veh_vendor2bus_cust
    WHERE (
        a.lhs_no LIKE @sUmbrellaSearchText OR
        lar.lar_numer LIKE @sUmbrellaSearchText
		or bc.cust_name like @sUmbrellaSearchText
    )

	and
	(lar.isfinal=0 or lar.isfinal is null) and a.lhs_final_br2branch =@nLoginBranch

    ORDER BY lar.row_id DESC;

	
	----------------------------------------
    -- 3. Result Set 3: LHS with LAR (Open/Closed Tab)
    ----------------------------------------
    SELECT TOP 1000
       lar.row_id as RowID,
        a.lhs_no AS LHSNumber,
        a.FlightNo AS FlightNumber,
        bc.cust_name AS BillingParty,
        lar.row_id AS LarId,
        lar.lar_numer AS LarNumber,
         isnull((select name from TBL_APP_LIST_ELM where row_id=lar.lar_state2app_elm),'') AS LarStatus,
        vt.type_id AS vehicletype,
        vm.rto_no AS VehicleNo
    FROM tbl_lhs_head a
    INNER JOIN tbl_lar_head lar ON lar.lar_lhs2lhs_head = a.row_id
    LEFT JOIN TBL_VEHICLE_MASTER vm ON vm.row_id = a.veh_no2vehicle_master
    LEFT JOIN TBL_VEHICLE_TYPE vt ON vt.row_id = a.lhs_veh_type2vehicle_type
    LEFT JOIN TBL_BUS_CUST bc ON bc.row_id = a.lhs_veh_vendor2bus_cust
    WHERE (
        a.lhs_no LIKE @sUmbrellaSearchText OR
        lar.lar_numer LIKE @sUmbrellaSearchText
		or bc.cust_name like @sUmbrellaSearchText
    )
	and lar.isfinal=1 and a.lhs_final_br2branch =@nLoginBranch
    ORDER BY lar.row_id DESC;
END;
