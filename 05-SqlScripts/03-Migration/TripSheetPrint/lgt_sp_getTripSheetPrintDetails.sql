IF EXISTS ( SELECT 1 
            FROM sys.objects 
            WHERE name = 'lgt_sp_getTripSheetPrintDetails' 
            AND type = 'P')
BEGIN
    DROP PROCEDURE  lgt_sp_getTripSheetPrintDetails  
END
GO

---       lgt_sp_getTripSheetPrintDetails   268678662

CREATE PROCEDURE lgt_sp_getTripSheetPrintDetails 
(
       @nEntityRowId INT
)
AS
BEGIN

    SET NOCOUNT ON;

    SELECT
        ISNULL(lhshed.row_id, 0)   AS row_id,
        ISNULL(lhshed.lhs_no, '')  AS lhs_no,
        ISNULL(lrhed.lr_id, '')      AS CN,
        ISNULL(rutmstr.route_name, '')   AS [Route],
        ISNULL(vehmstr.rto_no, '')      AS VehicleNo,
        ISNULL(vhtyp.type_id, '')    AS VehicleType,
        ISNULL(trailer.rto_no, '')    AS TrailerNO,
        ISNULL(lhshed.routedist, 0) AS Distance,
        ISNULL(fmcity.city_name, '')  AS OriginCity,
        ISNULL(desncity.city_name, '')   AS DestinationCity,
        ISNULL(triptyp.[name], '')  AS TypeOfTrip,
        ISNULL(lhshed.openodometer, 0)    AS OpeningOdometer,
        ISNULL(lhshed.closedodometer, 0)  AS ClosingOdometer,
        ISNULL(drivr.[name], '')   AS DriverName,
        ISNULL(drivr.bank_account_number, '')  AS BANK_ACC_NUMBER,
        ISNULL(drivr.bank_name, '')     AS BankName,
        ISNULL(drivr.joining_date, '') AS JoiningDate,

        ISNULL(lhshed.driv_lisence, '')   AS DrivingLicence,
        ISNULL(lhshed.driver_contact, '')  AS DriverMobileNo,
        ISNULL(lhshed.driver_passport_no, '')  AS DriverPassport,
        ISNULL(custr.cust_name, '')    AS Customer,
        ISNULL(lhshed.d_shortage_opn_amt, 0)     AS DRIVER_SHORTAGE_OPENING,    
        ISNULL(lhshed.d_shortage_amt, 0)     AS DRIVER_SHORTAGE_THIS_TRIP,    
        ISNULL(lhshed.d_shortage_closed_amt, 0)     AS DRIVER_SHORTAGE_CLSOING,    
        ISNULL(lhshed.fuel_exp, 0)  AS  MAINTENANCE_EXP,
        ISNULL(lhshed.add_exp, 0)  AS   ADDITIONAL_EXPENSE,
        ISNULL(lhshed.total_trip_exp, 0)  AS  Total_Trip_Exp,
        ISNULL(lhshed.net_pay, 0)  AS  NETPAYABLE	
		,isnull(lar.lar_numer,'') as LarNumber
        ,ISNULL(lhshed.entry_date, NULL) AS TripStartDate,
        ISNULL(lar.UnloadingComplete, NULL) AS TripEndDate,
        ISNULL(DATEDIFF(DAY, lhshed.entry_date, lar.UnloadingComplete),  0  ) AS NoOfDays,
        ISNULL(br.branch_name, '') AS BranchName		
		
    FROM tbl_lhs_head lhshed
   
	LEFT JOIN TBL_GDM_HEAD bgmhead ON bgmhead.gdm2lhs_headftl = lhshed.row_id
	LEFT JOIN TBL_GDM_DETAILS bgmdet ON bgmdet.gdm_det2gdm_head = bgmhead.row_id
	LEFT JOIN TBL_LR_HEAD lrhed ON lrhed.row_id = bgmdet.lr_dispatched2lr_head
	LEFT JOIN TBL_ROUTE_MASTER rutmstr ON rutmstr.row_id = lhshed.route2routemaster
	LEFT JOIN TBL_VEHICLE_MASTER vehmstr ON vehmstr.row_id = lhshed.veh_no2vehicle_master
	LEFT JOIN TBL_VEHICLE_TYPE vhtyp ON vhtyp.row_id = lhshed.lhs_veh_type2vehicle_type
	LEFT JOIN TBL_VEHICLE_MASTER trailer ON trailer.row_id = lhshed.trailornum2veh
	LEFT JOIN TBL_CITY fmcity ON fmcity.row_id = lhshed.from_city2city
	LEFT JOIN TBL_CITY desncity ON desncity.row_id = lhshed.lhs_city2city
	LEFT JOIN TBL_APP_LIST_ELM triptyp ON triptyp.row_id = lhshed.tripmode2applist
	LEFT JOIN tbl_employee_master drivr ON drivr.row_id = lhshed.driver2drivermaster
	LEFT JOIN TBL_BUS_CUST custr ON custr.row_id = lhshed.cust2buscust
	LEFT JOIN TBL_LAR_HEAD lar ON lar.lar_lhs2lhs_head = lhshed.row_id
	LEFT JOIN TBL_BRANCH br ON br.row_id = lhshed.lhs_org_br2branch


    WHERE lhshed.row_id = @nEntityRowId


	select 
	fuelex.row_id,
	bc.cust_name AS NameOfSupplier,
	fuelex.qty   AS QtyPurchase,
	fuelex.rate AS Rate,
	fuelex.amount AS TotleAmount

	from tbl_lhs_fuel_expence fuelex

	left join tbl_bus_cust bc on bc.row_id = fuelex.suppliername2bus_cust

	where 
	fuelex.lhs_fuelexpence2lhs_head = @nEntityRowId


	select  a.amount,
		 b.title as ChargeHead_Text	from tbl_lhs_charges a, (
				select tmpl_def.tml_id, chrg_head.row_id as chrg_row_id, chrg_head.chrg_code, chrg_head.title, tmpl_det.rank
				from tbl_chrg_tmpl_def tmpl_def, tbl_chrg_tmpl_det tmpl_det, tbl_chrg_head chrg_head
				where tmpl_det.chrg_tmpl_det2chrg_tmpl_def = tmpl_def.row_id    
				and   tmpl_det.chrg_tmpl_det2chrg_head = chrg_head.row_id    
				and   tmpl_def.tml_id = 'LHS'
			) b
		where a.lhs_chrg_hd2chrg_hd = b.chrg_row_id
		and   a.lhs_chrg_det2lhs_head = @nEntityRowId


END
GO