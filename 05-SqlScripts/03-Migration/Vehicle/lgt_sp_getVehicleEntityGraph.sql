IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getVehicleEntityGraph') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getVehicleEntityGraph;
END
GO
Create PROCEDURE lgt_sp_getVehicleEntityGraph  -- lgt_sp_getVehicleEntityGraph 805309006  
(  
    @nEntityRowId INT  
)  
AS  
BEGIN  
    SELECT  
 --VehicleVendorAccount  rto_no

   
        V.row_id,  
        V.veh_id,  
        V.rto_no,  
        V.phone_no,  
        V.chasis_no,  
        V.eng_no,  
        V.milage,  
        V.start_reading,  
        V.reading_cycle,  
        V.purchase_dt,  
        V.permit_dt,  
        V.ins_from,  
        V.ins_to,  
        V.rto_reg_dt,  
        V.home_tax,  
        V.puc_dt ,  
		V.pan_no,
        V.fitness_check,  
        V.vehicle2vehicle_type AS VehicleType_Code,  
  VT.[type_id] as VehicleType_Text,  
        V.vehicle_ownership2app_elm AS VehicleOwnershipType_Code,  
  elm4.[name] as VehicleOwnershipType_Text,  
        V.veh_vendor2account AS VehicleVendorAccount_Code,  
  BC.cust_name AS VehicleVendorAccount_Text,    
  isnull(V.veh_cond_status2app_elm,'') AS VehicleConditionStatus_Code,  
  elm3.[name] AS VehicleConditionStatus_Text,  
       V.veh_pan_no AS veh_pan_no,  
        V.veh_owner2contact AS VehicleOwnership_Code,-------  
  --C.fname AS VehicleOwnerContact_Text,-------  
  BV.cust_name  AS VehicleOwnership_Text,  
        V.veh2cost_center AS CostCenter_Code,  
  cost.name AS CostCenter_Text,  
        V.createDate,  
        V.updateDate,  
        V.vehicle_std_distance,  
        V.vehicle_std_amnt,  
        V.vehicle2branch AS Branch_Code,-----  
  B.branch_name AS Branch_Text,-----  
        V.card_no,  
        V.aadhar_no,  
        V.make,  
        V.year,  
        V.model,  
        V.drivername,  
        V.driver2drivermaster AS Driver_Code,
        ISNULL((SELECT TOP (1) employee.name FROM dbo.tbl_employee_master employee WITH (NOLOCK)
                WHERE employee.row_id = V.driver2drivermaster), '') AS Driver_Text,
        V.veh2ledger AS VehicleLedger_Code,
        ISNULL((SELECT TOP (1) ledger.sub_name FROM dbo.tbl_ledgers ledger WITH (NOLOCK)
                WHERE ledger.row_id = V.veh2ledger), '') AS VehicleLedger_Text,
        V.vehicledriver2contact AS DriverContact_code,  
  C1.fname AS DriverContact_Text,  
        V.insurence_no AS insurence_no,  
        V.rc_no,  
        V.rc_valid_till,  
        V.fit_cert_no,  
        V.fit_cert_valid_till ,  
        V.permit_no,  
        V.permit_valid_till,  
        isnull(V.is_stellantis_veh,0) AS is_stellantis_veh,  
        V.veh_trip_status2applist_elm AS TripStatus,  
     elm1.[name] AS tripname,  
        V.gps_longitude,  
        V.gps_latitude,  
        V.gps_location,  
        V.gps_datetime,  
        V.location_source,  
        V.Tracking_Source ,  
        V.lhs_no,  
  V.dimensions,  
  V.wheels ,  
  V.safeweight,  
        V.eng_type2app_elm AS EngineType_Code, 
  elm2.[name] AS EngineType_Text
  ,V.bankname2bank as BankName2Bank_Code,
  isnull((select sub_name from tbl_ledgers ldg where ldg.row_id=V.bankname2bank),'') as BankName2Bank_Text,
V.loanamt,
V.downpymntamt,
V.monthlyemi,
V.intrest,
V.loanstartdate,
V.loanenddate,
V.tenturetype2applist,
V.gpsid,
V.rto_reg_uptodt,
V.tollid,
V.driversal,
V.RcPath,
V.InsurancePath,
V.regstate2state as VehicleRegisterState_Code,
isnull((select state_name from TBL_STATE st where st.row_id =V.regstate2state),'') as VehicleRegisterState_Text,
V.AdharPath,
V.createdBy AS CreatedBy_Code,
ISNULL(creBy.login_id, '') AS CreatedBy_Text,
V.updatedBy AS UpdatedBy_Code,
ISNULL(updBy.login_id, '') AS UpdatedBy_Text
  ----------------------------------------------------------------------  
    FROM dbo.TBL_VEHICLE_MASTER V   
 LEFT JOIN TBL_VEHICLE_TYPE VT with (nolock)   
    ON CAST(V.vehicle2vehicle_type AS VARCHAR) = VT.row_id  
  
 --LEFT JOIN TBL_VEHICLE_TYPE VT with (nolock) on V.vehicle2vehicle_type = VT.row_id  
 --left join TBL_VEHICLE_TYPE vt1 with (nolock) on V.vehicle2vehicle_type = vt1.[type_id]  
 LEFT JOIN TBL_BUS_CUST BC with (nolock) on V.veh_vendor2account = BC.row_id  
 --LEFT JOIN tbl_contact C with (nolock) on V.veh_owner2contact = C.row_id  
 LEFT JOIN TBL_BUS_CUST BV with (nolock) on V.veh_owner2contact = BV.row_id  
 LEFT JOIN tbl_contact C1  with (nolock) on  V.vehicledriver2contact = C1.row_id  
 LEFT JOIN tbl_branch B with (nolock) on V.vehicle2branch = B.row_id  
 LEFT JOIN TBL_APP_LIST_ELM elm1 with (nolock) on V.veh_trip_status2applist_elm = elm1.row_id  
 LEFT JOIN TBL_APP_LIST_ELM elm2 with (nolock) on V.eng_type2app_elm = elm2.row_id  
 LEFT JOIN TBL_APP_LIST_ELM elm3 with (nolock) on V.veh_cond_status2app_elm = elm3.row_id  
    LEFT JOIN TBL_APP_LIST_ELM elm4 with (nolock) on V.vehicle_ownership2app_elm = elm4.row_id  
 LEFT JOIN TBL_COST_CENTERS cost with (nolock) on V.veh2cost_center = cost.row_id  
 LEFT JOIN tbl_user creBy with (nolock) on creBy.row_id=V.createdBy
 LEFT JOIN tbl_user updBy with (nolock) on updBy.row_id=V.updatedBy
      
    WHERE V.row_id = @nEntityRowId  

	select 
	vd.row_id,
	vd.rowid2vehiclemstr,
	vd.doctype2applist as DocType2AppList_Code,
	isnull((select name from TBL_APP_LIST_ELM al where al.row_id=vd.doctype2applist),'') as DocType2AppList_Text
	,vd.docpath
	,vd.validfrom
	,vd.validupto,
	vd.filename,
	vd.renueamt,
	vd.Doc_No,
    vd.Doc_Remark,
	vd.img_name,
    vd.attachmentid,
    vd.img_extension
	from TBL_VEHICLE_DOCUMENTS vd
	where 
		vd.rowid2vehiclemstr=@nEntityRowId  
    SELECT
    va.row_id,
    va.rowid2vehiclemaster,
    va.part_no as PartNo_Code,
	(select Part_no from TBL_ITEM_PURCHASE Itm  where  va.part_no = Itm.row_id  ) as PartNo_Text,
    va.part_name,
    va.remark,
    va.issue_date,
    --va.status
	va.status as Status_Code,
	isnull((select name from TBL_APP_LIST_ELM al where al.row_id=va.status),'') as Status_Text
	
    FROM Tbl_Vehicle_MasterAccessories va

    WHERE va.rowid2vehiclemaster = @nEntityRowId

	 SELECT
    ve.row_id,
    ve.rowid2vehicleemi,
    ve.Year,
	ve.Month,
    ve.Amount,
   ve.Issue_Date,
	ve.status as Status_Code,
	isnull((select name from TBL_APP_LIST_ELM al where al.row_id=ve.status),'') as Status_Text
	
    FROM Tbl_Vehicle_EmiDetail ve

    WHERE ve.rowid2vehicleemi = @nEntityRowId

  PRINT('Data fetched')  
END  
  
  
--------------------------------------------------------------------------------------------  
  


