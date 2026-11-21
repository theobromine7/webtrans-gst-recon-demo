CREATE OR ALTER PROCEDURE [dbo].[lgt_sp_getTripEntityGraph]        
    @nEntityRowId INT        
AS        
BEGIN        
    SET NOCOUNT ON;      
 DECLARE @VehicleId INT;    
 DECLARE @TripCreateDate DATETIME;    
 DECLARE @IsFinalClose BIT;    
 DECLARE @VehicleCurrentTripId INT;    
    
SELECT    
    @VehicleId = t.vehicle_no,    
    @TripCreateDate = t.createDate,    
    @IsFinalClose = t.is_final_close    
FROM tbl_trip t    
WHERE t.row_id = @nEntityRowId;    
    
SELECT @VehicleCurrentTripId = v.row_id2trip    
FROM tbl_vehicle_master v    
WHERE v.row_id = @VehicleId;    
    
    
        
    -- 1. Trip master        
 SELECT         
        t.row_id,        
        t.vehicle_no AS VehicleNo_Code,   -- original reference        
        v.rto_no        AS VehicleNo_Text ,    
        t.driver_name,    
        CAST(t.empty_run_km AS FLOAT) AS empty_run_km,    
        CAST(t.gps_km AS FLOAT) AS gps_km,    
        CAST(t.loaded_km AS FLOAT) AS loaded_km,    
        CAST(t.operation_km AS FLOAT) AS operation_km, CAST(t.start_km AS FLOAT) AS start_km, CAST(t.close_km AS FLOAT) AS close_km,    
        t.close_date,  
        t.document_from_date,
        t.document_to_date,
        t.createDate,
        t.updateDate,
        t.createdBy,
        t.updatedBy,
        t.createdIP,
        t.updatedIP,
		
  t.is_final_close,    
  --isnull(t.is_final_close,0)as IsFinaltrip,    
  t.is_now_settle,    
  t.trip_id-- human-readable text     
  ,t.bankledger2ledger as BankLedger_Code  
  ,(select sub_name from TBL_LEDGERS where row_id=t.bankledger2ledger) as BankLedger_Text  
  ,t.driver2employee as Driver_Code  
   ,(select name from tbl_employee_master where row_id=t.driver2employee) as Driver_Text
   ,t.trip_create2user as TripCreateUser
   ,t.trip_create2branch as TripCreateBranch_Code
   ,(select branch_name from tbl_branch where row_id=t.trip_create2branch) as TripCreateBranch_Text
   ,t.trip_update2branch as TripUpdateBranch_Code
   ,(select branch_name from tbl_branch where row_id=t.trip_update2branch) as TripUpdateBranch_Text
   ,t.chq_no,t.chq_date,  
   t.paymode2applist as PayMode_Code  
    ,(select name from TBL_APP_LIST_ELM where row_id=t.paymode2applist) as PayMode_Text  
  
    FROM tbl_trip t        
    LEFT JOIN tbl_vehicle_master v        
        ON t.vehicle_no = v.row_id        
    WHERE t.row_id = @nEntityRowId;        
       
    -- 2. Empty runs        
    SELECT     
 em.row_id,    
 em.trip2trip,    
 em.km, em.empty_run_type2app_elm AS EmptyRunType_Code, ert.name AS EmptyRunType_Text,    
 em.fromarea2_area as FromArea_Code,    
 em.toarea2_area as ToArea_Code,    
 ar1.name as FromArea_Text,    
 ar2.name as ToArea_Text,    
 em.IsExcluded,    
 remarks    
    FROM tbl_trip_empty_run  em     
 LEFT JOIN tbl_area ar1 on ar1.row_id=em.fromarea2_area    
 LEFT JOIN tbl_area ar2 on ar2.row_id=em.toarea2_area LEFT JOIN tbl_app_list_elm ert ON ert.row_id = em.empty_run_type2app_elm    
    
    WHERE em.trip2trip = @nEntityRowId;        
        
    -- 3. Advances        
  exec lgt_sp_getTripAdvances_ReadModel @nEntityRowId    
    
     
       
        
    -- 4. Diesels        
   SELECT       
    f.row_id,    
    f.fuel_id,    
     
    
    -- Vehicle    
    f.vehicle2vehicle AS Vehicle_Code,    
    v.rto_no AS Vehicle_Text,    
    
    f.fuel_date,    
    f.trip_id2trip_head,    
    f.lhs_id2lhs_head,    
    
    -- Fuel Type    
    f.fuel_type2app_elm AS FuelType_Code,    
    al.name AS FuelType_Text,    
    
    -- Vendor    
    f.vendor2bus_cust AS Vendor_Code,    
    bc.cust_name AS Vendor_Text,    
    
    f.openodo_meter,    
    f.closedoldodo_meter,    
    f.liter,    
    f.rate,    
    f.total_amount,    
    f.ref_no,    
    f.IsExcluded,    
    
    -- Payment Method    
    f.payment_method2app_elm AS PaymentMethod_Code,    
    alp.name AS PaymentMethod_Text,    
    
    -- Driver    
    f.driver2driver AS Driver_Code,    
    COALESCE(emp.name, dr.[name], tripDriver.driver_name, '') AS Driver_Text,    
    
    -- DocType    
    COALESCE(f.Doc_Type2app_list, f.doc_type2app_elm) AS DocType_Code,    
    CASE    
        WHEN lhs.row_id IS NOT NULL THEN 'LHS'    
        WHEN fm.row_id IS NOT NULL THEN 'FIRSTMILE'    
        WHEN ts.row_id IS NOT NULL THEN 'DRS'    
        ELSE COALESCE(dt.name, dtOld.name, '')    
    END AS DocType_Text,    
    
    -- DocNo (dynamic based on DocType)    
    COALESCE(f.Doc_Id, f.doc_no) AS DocNo_Code,    
    
    CASE     
        WHEN lhs.row_id IS NOT NULL    
            THEN lhs.lhs_no    
        WHEN fm.row_id IS NOT NULL    
            THEN fm.firstmile_no    
        WHEN ts.row_id IS NOT NULL    
        THEN ts.temposheet_no    
        ELSE NULL    
    END AS DocNo_Text,    
    
    f.status2app_elm    
    
FROM tbl_fuel_details f    
    
-- Vehicle    
LEFT JOIN TBL_VEHICLE_MASTER v ON v.row_id = f.vehicle2vehicle    
    
-- Fuel Type    
LEFT JOIN TBL_APP_LIST_ELM al ON al.row_id = f.fuel_type2app_elm    
    
-- Vendor    
LEFT JOIN TBL_BUS_CUST bc ON bc.row_id = f.vendor2bus_cust    
    
-- Payment Method    
LEFT JOIN TBL_APP_LIST_ELM alp ON alp.row_id = f.payment_method2app_elm    
    
-- Driver    
LEFT JOIN tbl_driver_master dr ON dr.row_id = f.driver2driver    
LEFT JOIN tbl_employee_master emp ON emp.row_id = f.driver2driver    
LEFT JOIN tbl_trip tripDriver ON tripDriver.row_id = f.trip_id2trip_head    
    
-- DocType lookup    
LEFT JOIN TBL_APP_LIST_ELM dt ON dt.row_id = f.Doc_Type2app_list    
LEFT JOIN TBL_APP_LIST_ELM dtOld ON dtOld.row_id = f.doc_type2app_elm    
    
-- Head Tables (dynamic)    
LEFT JOIN TBL_LHS_HEAD lhs ON lhs.row_id = COALESCE(f.Doc_Id, f.doc_no)    
LEFT JOIN TBL_FIRSTMILE_HEAD fm ON fm.row_id = COALESCE(f.Doc_Id, f.doc_no)    
LEFT JOIN TBL_TEMPOSHEET_HEAD ts ON ts.row_id = COALESCE(f.Doc_Id, f.doc_no)    
    
WHERE f.trip_id2trip_head = @nEntityRowId;    
    
    
        
        
    -- 5. Fastags        
 SELECT         
        t.row_id,        
        t.reference_no,        
        t.fastag_date,    
  t.IsExcluded,    
      
        t.amount,        
        t.place,        
        t.remark,        
        t.create_branch2branch,        
        t.dept2dept,        
        t.bus_acc2acc,        
        t.fin_year2fin_year,        
        t.create_date,        
        t.create_user,        
        t.modify_date,        
        t.modify_user,    
    
        -- DocNo code    
        t.Doc_Id AS DocNo_Code,    
    
        -- Prefer the stored document type, but still resolve older/bad rows    
        -- whose Doc_Type2app_list was saved with a non-document value.    
        CASE     
            WHEN app.name = 'LHS' THEN lhs2.lhs_no    
            WHEN app.name = 'FIRSTMILE' THEN fm.firstmile_no    
   WHEN app.name = 'DRS' THEN ts.temposheet_no    
            ELSE COALESCE(lhs2.lhs_no, fm.firstmile_no, ts.temposheet_no)    
        END AS DocNo_Text,    
    
        CASE    
            WHEN app.name IN ('LHS', 'FIRSTMILE', 'DRS') THEN t.Doc_Type2app_list    
            WHEN lhs2.row_id IS NOT NULL THEN 268435647    
            WHEN fm.row_id IS NOT NULL THEN t.Doc_Type2app_list    
            WHEN ts.row_id IS NOT NULL THEN 269435577    
            ELSE t.Doc_Type2app_list    
        END AS DocType_Code,    
        CASE    
            WHEN app.name IN ('LHS', 'FIRSTMILE', 'DRS') THEN app.name    
            WHEN lhs2.row_id IS NOT NULL THEN 'LHS'    
            WHEN fm.row_id IS NOT NULL THEN 'FIRSTMILE'    
            WHEN ts.row_id IS NOT NULL THEN 'DRS'    
            ELSE app.name    
        END AS DocType_Text,    
    
        t.tax_type2app_elm,    
        CAST(app1.row_id AS VARCHAR) AS TaxType2AppElm_Code,    
        app1.name AS TaxType2AppElm_Text,    
    
        t.vehicle2vehicle_master,    
        CAST(v.row_id AS VARCHAR) AS Vehicle2VehicleMaster_Code,    
        v.rto_no AS Vehicle2VehicleMaster_Text,    
    
        t.lhs_id2lhs_head,    
        CAST(lhs.row_id AS VARCHAR) AS LhsId2LhsHead_Code,    
        lhs.lhs_no AS LhsId2LhsHead_Text,    
    
        t.trip_id2trip_head,    
        CAST(trip.row_id AS VARCHAR) AS TripId2TripHead_Code,    
        trip.trip_id AS TripId2TripHead_Text,    
    
        t.trip2trip,    
        t.place,    
        ar.name AS Place_Text,    
        t.place AS Place_Code,    
       t.bankledger2ledger as BankName_Code,
		isnull((select sub_name from TBL_LEDGERS where row_id= t.bankledger2ledger ),'')
		as BankName_Code,

        t.payment_mode2app_elm as PaymentMode_Code,
		isnull((select name from TBL_APP_LIST_ELM where row_id= t.payment_mode2app_elm),'')
		as PaymentMode_Text,

        t.transaction_id,
        t.transaction_date,
        t.status2app_elm,    
        CAST(app2.row_id AS VARCHAR) AS Status2AppElm_Code,    
        app2.name AS Status2AppElm_Text    
    
FROM tbl_toll_tax_detail t    
LEFT JOIN TBL_APP_LIST_ELM app1 ON app1.row_id = t.tax_type2app_elm    
LEFT JOIN TBL_APP_LIST_ELM app  ON app.row_id = t.Doc_Type2app_list    
LEFT JOIN TBL_LHS_HEAD lhs2 ON lhs2.row_id = t.Doc_Id    
LEFT JOIN TBL_FIRSTMILE_HEAD fm ON fm.row_id = t.Doc_Id    
LEFT JOIN tbl_vehicle_master v ON v.row_id = t.vehicle2vehicle_master    
LEFT JOIN tbl_lhs_head lhs ON lhs.row_id = t.lhs_id2lhs_head    
LEFT JOIN tbl_trip trip ON trip.row_id = t.trip_id2trip_head    
LEFT JOIN tbl_app_list_elm app2 ON app2.row_id = t.status2app_elm    
LEFT JOIN tbl_area ar ON ar.row_id = t.place    
LEFT JOIN TBL_TEMPOSHEET_HEAD ts  ON ts.row_id = t.Doc_Id    
    
WHERE t.trip2trip = @nEntityRowId;    
        
        
    -- 6. LAS Indents        
--   SELECT lhs.*, tr.*    
--FROM tbl_lhs_head lhs    
--JOIN tbl_trip tr     
--    ON tr.vehicle_no = lhs.veh_no2vehicle_master    
    
    
    
    
--WHERE tr.row_id = @nEntityRowId;    
SELECT    
    a.row_id     ,                            -- AS RowId,    
                               --AS Exclude,    
    a.lhs_no     ,                             --AS LhsNo,    
    a.lhs_cloned_from    ,                     --AS LhsCloneNo,    
    
    -- ObjectReference fields (CRITICAL)    
    a.lhs_state2app_elm                       AS State_Code,    
    s.name                                    AS State_Text,    
    
    a.lhs_status2app_elm                      AS Status_Code,    
    st.name                                   AS Status_Text,    
    
    a.load_type2app_list_elm                  AS LoadType_Code,    
    lt.name                                   AS LoadType_Text,    
    
    
 --select * from tbl_lhs_head where row_id=268435684    
    a.applied_contract2cntr_head              AS AppliedContract_Code,    
    ch.cntr_id                                AS AppliedContract_Text,    
    
    a.petrol_pump_vendor2bus_cust             AS PetrolPumpVendor_Code,    
    bc1.cust_name                             AS PetrolPumpVendor_Text,    
    
    a.lhs_org_br2branch                       AS OriginalBranch_Code,    
    br1.branch_name                           AS OriginalBranch_Text,    
    
    a.lhs_final_br2branch                     AS FinalBranch_Code,    
    br2.branch_name                           AS FinalBranch_Text,    
    
    a.lhs_curr_br2branch                      AS CurrentBranch_Code,    
    br3.branch_name                           AS CurrentBranch_Text,    
    
    a.from_city2city                          AS FromCity_Code,    
    c1.city_name                              AS FromCity_Text,    
    
    a.lhs_city2city                           AS DestinationCity_Code,    
    c2.city_name                              AS DestinationCity_Text,    
    
    a.lhs_create2user                         AS CreatedByUser_Code,    
    u.login_id                                AS CreatedByUser_Text,    
    
    a.lhs_created2bus_acc                     AS CreatedForAccount_Code,    
    acc.name                                  AS CreatedForAccount_Text,    
    
    a.lhs_created2bus_dept                    AS CreatedByDept_Code,    
    dpt.name                                  AS CreatedByDept_Text,    
    
    a.veh_no2vehicle_master                   AS VehicleRtoNo_Code,    
    vm.rto_no                                 AS VehicleRtoNo_Text,    
    
    a.lhs_veh_owner_type2app_elm              AS VehicleNature_Code,    
    vn.name                                   AS VehicleNature_Text,    
    
    a.lhs_veh_vendor2bus_cust                 AS VehicleVendor_Code,    
    bc2.cust_name                             AS VehicleVendor_Text,    
    
    a.lhs_veh_type2vehicle_type               AS VehicleType_Code,    
    vt.type_id                                AS VehicleType_Text,    
    
    a.bal_payableat2branch                    AS BalancePayableAtBranch_Code,    
    br4.branch_name                           AS BalancePayableAtBranch_Text,    
    
    a.adv_payableat2branch                    AS AdvancePayableAtBranch_Code,    
    br5.branch_name                           AS AdvancePayableAtBranch_Text,    
    
    a.drivermaster2contact                    AS DriverMaster_Code,    
    dc.fname                                  AS DriverMaster_Text,    
     
    -- Primitive fields (safe)    
    a.veh_no                                  ,--AS VehicleNo,    
    a.create_dt                               ,--AS CreatedDate,    
    a.entry_date                              ,--AS EntryDate,    
    a.lhs_weight                             ,-- AS LhsWeight,    
    a.tds_percentage                          ,--AS TdsPercentage,    
    a.driver_name                             ,--AS DriverName,    
    a.driver_contact                          ,--AS DriverCellNo,    
    a.vehicle_contact                         ,--AS VehicleCellNo,    
    a.std_freight                             ,--AS StdFreight,    
    a.diesel                                  ,--AS Diesel,    
    a.std_diesel                              ,--AS StdDiesel,    
    a.demand_amount                           ,--AS DemandAmount,    
    a.demand_approved_amount                  ,--AS ApprovedDemandAmount,    
    a.demand_status2app_list_elm              AS DemandStatus_Code,    
    ds.name                                   AS DemandStatus_Text,    
    a.demand_approved_date                    ,--AS DemandApprovedDate,    
    a.demand_approved_user2user               AS DemandApprovedBy_Code,    
    du.login_id                               AS DemandApprovedBy_Text,    
    a.eway_bill_no                            ,--AS EwayBillNo,    
    a.remarks                                 ,--AS Remarks,    
    a.trip_id,                               -- AS TripId    
    a.IsExcluded, touch.TouchingBranches    
FROM tbl_lhs_head a OUTER APPLY (SELECT STRING_AGG(x.branch_name, ', ') AS TouchingBranches FROM (SELECT DISTINCT b.branch_name FROM tbl_lhs_det ld INNER JOIN tbl_gdm_head gh ON gh.row_id = ld.lhs_gdm2gdm_head INNER JOIN tbl_branch b ON b.row_id = gh.gdm_to_br2branch WHERE ld.lhs_det2lhs_head = a.row_id AND NULLIF(LTRIM(RTRIM(b.branch_name)), '') IS NOT NULL) x) touch    
LEFT JOIN tbl_app_list_elm s   ON s.row_id = a.lhs_state2app_elm    
LEFT JOIN tbl_app_list_elm st  ON st.row_id = a.lhs_status2app_elm    
LEFT JOIN tbl_app_list_elm lt  ON lt.row_id = a.load_type2app_list_elm    
LEFT JOIN tbl_cntr_head ch     ON ch.row_id = a.applied_contract2cntr_head    
LEFT JOIN tbl_bus_cust bc1     ON bc1.row_id = a.petrol_pump_vendor2bus_cust    
LEFT JOIN tbl_branch br1       ON br1.row_id = a.lhs_org_br2branch    
LEFT JOIN tbl_branch br2       ON br2.row_id = a.lhs_final_br2branch    
LEFT JOIN tbl_branch br3       ON br3.row_id = a.lhs_curr_br2branch    
LEFT JOIN tbl_city c1          ON c1.row_id = a.from_city2city    
LEFT JOIN tbl_city c2          ON c2.row_id = a.lhs_city2city    
LEFT JOIN tbl_user u           ON u.row_id = a.lhs_create2user    
LEFT JOIN tbl_bus_acc acc      ON acc.row_id = a.lhs_created2bus_acc    
LEFT JOIN tbl_bus_dept dpt     ON dpt.row_id = a.lhs_created2bus_dept    
LEFT JOIN tbl_vehicle_master vm ON vm.row_id = a.veh_no2vehicle_master    
LEFT JOIN tbl_app_list_elm vn  ON vn.row_id = a.lhs_veh_owner_type2app_elm    
LEFT JOIN tbl_bus_cust bc2     ON bc2.row_id = a.lhs_veh_vendor2bus_cust    
LEFT JOIN tbl_vehicle_type vt  ON vt.row_id = a.lhs_veh_type2vehicle_type    
LEFT JOIN tbl_branch br4       ON br4.row_id = a.bal_payableat2branch    
LEFT JOIN tbl_branch br5       ON br5.row_id = a.adv_payableat2branch    
LEFT JOIN tbl_contact dc       ON dc.row_id = a.drivermaster2contact    
LEFT JOIN tbl_app_list_elm ds  ON ds.row_id = a.demand_status2app_list_elm    
LEFT JOIN tbl_user du          ON du.row_id = a.demand_approved_user2user    
    
WHERE    
(    
    a.lhs_head2trip = @nEntityRowId    
    OR (    
        ISNULL(a.lhs_head2trip, -1) IN (-1, 0)    
        AND a.veh_no2vehicle_master = @VehicleId    
        AND (    
            ISNULL(@IsFinalClose, 0) = 1    
            OR (    
                @VehicleCurrentTripId = @nEntityRowId    
                AND COALESCE(a.create_dt, a.entry_date, @TripCreateDate) >= 
				ISNULL(@TripCreateDate, COALESCE(a.create_dt, a.entry_date, @TripCreateDate))    
            )    
        )    
    )    
)    
--and ISNULL(a.isFinal, 0)=0    
--AND UPPER(ISNULL(st.elm_ref, '')) NOT IN ('LHS_STATUS_CLOSED', 'CLOSED', 'DELIVERED', 'CANCELED', 'CANCELLED', 'PARKED')    
--AND UPPER(ISNULL(st.name, '')) NOT IN ('CLOSED', 'DELIVERED', 'CANCELED', 'CANCELLED', 'PARKED');    
    
    
    
    
    
/*------------------------------------------------------------    
  DRS HEAD    
------------------------------------------------------------*/    
SELECT     
    th.row_id                              ,--AS RowId,    
    th.temposheet_no                   ,--AS DRSNo,    
    th.IsExcluded,    
    th.drivername                          ,--AS drivername,    
    th.createdatetime                     ,--AS EntryDate,    
    th.tdate                              ,--AS tdate,    
    th.ttime                              ,--AS ttime,    
    th.remarks                            ,--AS Remark,    
    th.contactno                          ,--AS DriverNumber,    
    
 th.vendor2bus_Cust                    AS VehicleVendor_Code,    
    bc.cust_name                          AS VehicleVendor_Text,    
    
    th.ts_vehicle2vehicle                 AS VehicleRtoNo_Code,    
    vm.rto_no                             AS VehicleRtoNo_Text,    
    
    th.ts_from2branch                     AS CreatedByBranch_Code,    
    br.branch_name                        AS CreatedByBranch_Text,    
    
    th.ts_create2user                     AS CreatedByUser_Code,    
    u.login_id                           AS CreatedByUser_Text,    
    
    th.ts_status2app_elm                  AS DRSStatus_Code,    
    st.name                               AS DRSStatus_Text,    
    
    th.temposheet_superviser2contact      AS Supervisor_Code,    
    sup.cust_name                         AS Supervisor_Text,    
    
    th.temposheet_loader2contact          AS Loader_Code,    
    ld.salutation + ' ' + ld.fname + ' ' + ld.lname AS Loader_Text,    
    
    ISNULL(th.ConsolidateEwayBills,'')    AS ConsolidateEwayBill,    
    
    th.temp2dept                          AS CreatedByDepart_Code,    
    d.name                           AS CreatedByDepart_Text,    
    
    th.tempo2buisness_acc                 AS CreatedByBuisnessAcc_Code,    
    ba.name                       AS CreatedByBuisnessAcc_Text,    
    
    th.temofrom2area                     AS FromLocation_Code,    
    ar1.name                        AS FromLocation_Text,    
    
    
    
     
    th.tempoto2area                      AS ToLocation_Code,    
    ar2.name                        AS ToLocation_Text    
    
    
     
FROM TBL_TEMPOSHEET_HEAD th WITH (NOLOCK)    
LEFT JOIN tbl_bus_cust bc        ON bc.row_id = th.vendor2bus_Cust    
LEFT JOIN tbl_vehicle_master vm ON vm.row_id = th.ts_vehicle2vehicle    
LEFT JOIN tbl_branch br          ON br.row_id = th.ts_from2branch    
LEFT JOIN tbl_user u             ON u.row_id = th.ts_create2user    
LEFT JOIN tbl_app_list_elm st    ON st.row_id = th.ts_status2app_elm    
LEFT JOIN tbl_bus_cust sup       ON sup.row_id = th.temposheet_superviser2contact    
LEFT JOIN tbl_contact ld         ON ld.row_id = th.temposheet_loader2contact    
LEFT JOIN tbl_bus_dept d         ON d.row_id = th.temp2dept    
LEFT JOIN tbl_bus_acc ba         ON ba.row_id = th.tempo2buisness_acc    
LEFT JOIN tbl_area ar1           ON ar1.row_id = th.temofrom2area    
LEFT JOIN tbl_area ar2           ON ar2.row_id = th.tempoto2area    
WHERE    
(    
    th.ts_head2trip = @nEntityRowId    
    OR (    
        ISNULL(th.ts_head2trip, -1) IN (-1, 0)    
        AND th.ts_vehicle2vehicle = @VehicleId    
        AND (    
            ISNULL(@IsFinalClose, 0) = 1    
            OR (    
                @VehicleCurrentTripId = @nEntityRowId    
                AND COALESCE(th.createdatetime, th.tdate, @TripCreateDate) >= ISNULL(@TripCreateDate, COALESCE(th.createdatetime, th.tdate, @TripCreateDate))    
            )    
        )    
)    
)    
--AND UPPER(ISNULL(st.elm_ref, '')) NOT IN ('SETTLED', 'CLOSED', 'DELIVERED', 'CANCELED', 'CANCELLED')    
--AND UPPER(ISNULL(st.name, '')) NOT IN ('SETTLED', 'CLOSED', 'DELIVERED', 'CANCELED', 'CANCELLED');    
    
    
    
    
     
     SELECT distinct        
        thead.row_id,        
                
        thead.description,        
        thead.remark,        
            
        
        -- Vehicle        
        thead.vehicle2vehicle_master AS Vehicle_Code,        
        (SELECT vm.rto_no         
         FROM TBL_VEHICLE_MASTER vm WITH (NOLOCK)         
         WHERE vm.row_id = thead.vehicle2vehicle_master) AS Vehicle_Text,     
        
    -- Lhs        
        thead.lhs_id2lhs_head AS LhsHead_Code,        
        (SELECT lh.lhs_no        
         FROM TBL_LHS_HEAD lh WITH (NOLOCK)         
         WHERE lh.row_id = thead.lhs_id2lhs_head) AS LhsHead_Text,        
        thead.Doc_Type2app_list AS DocType_Code,
        CASE
            WHEN thead.lhs_id2lhs_head IS NOT NULL THEN 'LHS'
            WHEN EXISTS (SELECT 1 FROM TBL_TEMPOSHEET_HEAD ts WITH (NOLOCK) WHERE ts.row_id = thead.Doc_Id) THEN 'DRS'
            WHEN EXISTS (SELECT 1 FROM TBL_LHS_HEAD lh WITH (NOLOCK) WHERE lh.row_id = thead.Doc_Id) THEN 'LHS'
            ELSE COALESCE((SELECT elm.name FROM TBL_APP_LIST_ELM elm WITH (NOLOCK)
                           WHERE elm.row_id = thead.Doc_Type2app_list), '')
        END AS DocType_Text,
        COALESCE(thead.Doc_Id, thead.lhs_id2lhs_head) AS DocNo_Code,
        CASE
            WHEN thead.lhs_id2lhs_head IS NULL
                 AND EXISTS (SELECT 1 FROM TBL_TEMPOSHEET_HEAD ts WITH (NOLOCK) WHERE ts.row_id = thead.Doc_Id)
                THEN (SELECT ts.temposheet_no FROM TBL_TEMPOSHEET_HEAD ts WITH (NOLOCK)
                      WHERE ts.row_id = thead.Doc_Id)
            ELSE (SELECT lh.lhs_no FROM TBL_LHS_HEAD lh WITH (NOLOCK)
                  WHERE lh.row_id = COALESCE(thead.Doc_Id, thead.lhs_id2lhs_head))
        END AS DocNo_Text,
        -- Trip        
        thead.trip_id2trip_head AS TripHead_Code,        
        (SELECT trip.tripid         
         FROM TBL_TRIP_HEAD trip WITH (NOLOCK)         
         WHERE trip.row_id = thead.trip_id2trip_head) AS TripHead_Text,        
        
        -- Charge Head        
        thead.charge2charge_head AS ChargeHead_Code,        
        (SELECT ch.title         
     FROM TBL_CHRG_HEAD ch WITH (NOLOCK)         
         WHERE ch.row_id = thead.charge2charge_head) AS ChargeHead_Text,        
        
        thead.amount,        
        
        -- Payment Mode        
        thead.payment_mode2app_elm AS PaymentMode_Code,        
        (SELECT elm.name         
         FROM TBL_APP_LIST_ELM elm WITH (NOLOCK)         
         WHERE elm.row_id = thead.payment_mode2app_elm) AS PaymentMode_Text,        
        
        thead.transaction_date,        
        thead.transaction_id,        
        
        -- Approval Status        
        thead.approval_status2app_elm AS ApprovalStatus_Code,        
        (SELECT elm.elm_ref         
         FROM TBL_APP_LIST_ELM elm WITH (NOLOCK)         
         WHERE elm.row_id = thead.approval_status2app_elm) AS ApprovalStatus_Text,        
        
        -- Status        
        thead.status2app_elm AS OpsStatus_Code,        
        (SELECT elm.name         
         FROM TBL_APP_LIST_ELM elm WITH (NOLOCK)         
         WHERE elm.row_id = thead.status2app_elm) AS OpsStatus_Text,        
        
        -- Branch        
        thead.create_branch2branch AS CreateBranch_Code,        
        (SELECT br.branch_name         
         FROM TBL_BRANCH br WITH (NOLOCK)         
         WHERE br.row_id = thead.create_branch2branch) AS CreateBranch_Text,        
        
        -- Dept        
        thead.dept2dept AS Dept_Code, '' As Dept_Text,       
              
        
        -- Business Account        
        thead.bus_acc2acc AS BusAccount_Code,        
        (SELECT a.bus_ac_id         
         FROM TBL_BUS_ACC a WITH (NOLOCK)         
         WHERE a.row_id = thead.bus_acc2acc) AS BusAccount_Text,        
        
        -- Financial Year        
        thead.fin_year2fin_year AS FinYear_Code,        
        (SELECT fy.year1         
         FROM TBL_FIN_YEAR fy WITH (NOLOCK)         
         WHERE fy.row_id = thead.fin_year2fin_year) AS FinYear_Text,        
        
        -- Audit fields        
        thead.create_date,        
        thead.create_user,        
        thead.modify_date,        
        thead.modify_user,      
  thead.createdIp,      
  thead.updatedIp,    
  thead.IsExcluded      
        
    FROM        
        TBL_TRIP_EXPENSE_DETAILS thead WITH (NOLOCK)        
    WHERE        
        thead.trip_id2trip_head = @nEntityRowId    
    
END;
