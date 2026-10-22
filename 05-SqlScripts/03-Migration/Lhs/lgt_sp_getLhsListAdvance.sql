if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getLhsListAdvance' and type = 'P')
begin
   drop procedure lgt_sp_getLhsListAdvance;
end

go

create PROCEDURE lgt_sp_getLhsListAdvance
(
    @nLoginBranch INT,
    @sUmbrellaSearchText VARCHAR(30),
    @lIsShowOpenLhsList BIT,
    @fromDate DATETIME = NULL,
    @toDate DATETIME = NULL
)
AS
BEGIN

    DECLARE @nLhsTypeRowId INT = dbo.rwf_fn_getAppListElmRowId('LHS_TYPE','FTL_LHS')
    DECLARE @nLhsTypeRowIdFleet INT = dbo.rwf_fn_getAppListElmRowId('LHS_TYPE','FLEET_LHS')

    SELECT   TOP 200
        a.row_id, 
        a.lhs_no, 
        FORMAT(a.create_dt,'dd-MM-yyyy') AS create_dt, 

        a.lhs_type2app_list_elm AS LhsType_Code, 
        (SELECT name FROM tbl_app_list_elm WHERE row_id = a.lhs_type2app_list_elm) AS LhsType_Text,

        a.lhs_curr_br2branch AS CurrentBranch_Code, 
        b.branch_name AS CurrentBranch_Text,
		a.lhs_veh_vendor2bus_cust as VehicleVendor_Code,
		bc.cust_name as VehicleVendor_Text,
        a.lhs_final_br2branch AS FinalBranch_Code,  
        c.branch_name AS FinalBranch_Text,
		vt.row_id as VehicleType_Code,
		vt.type_id as VehicleType_Text,
        a.lhs_status2app_elm AS Status_Code, 
        e.name AS Status_Text,

        a.load_type2app_list_elm AS LoadType_Code, 
        (SELECT name FROM tbl_app_list_elm WHERE row_id = a.load_type2app_list_elm) AS LoadType_Text,

        a.veh_no2vehicle_master AS VehicleRtoNo_Code, 
        d.rto_no AS VehicleRtoNo_Text,

        a.trip_id

    FROM tbl_lhs_head a
    INNER JOIN tbl_branch b ON a.lhs_curr_br2branch = b.row_id
    INNER JOIN tbl_branch c ON a.lhs_final_br2branch = c.row_id
    INNER JOIN tbl_vehicle_master d ON a.veh_no2vehicle_master = d.row_id
    INNER JOIN tbl_bus_cust bc ON a.lhs_veh_vendor2bus_cust = bc.row_id
    left JOIN TBL_VEHICLE_TYPE vt ON vt.row_id = a.lhs_veh_type2vehicle_type
    INNER JOIN tbl_app_list_elm e ON a.lhs_status2app_elm = e.row_id
    --INNER JOIN TBL_LHS_CHARGES lc ON lc.lhs_chrg_det2lhs_head = a.row_id

   
    CROSS APPLY (
        SELECT 
            CASE 
                WHEN EXISTS (
                    SELECT 1
                    FROM [TBL_REFERENCE ] rf
                    INNER JOIN tbl_bill_challans_det bd
                        ON bd.bill_chal2challan = rf.row_id
                    WHERE rf.referenceid = a.lhs_no
                      AND rf.Ref_FromDocument = 'LHS'
                      AND rf.ref_type2app_elm = 268435682
                      AND rf.amt_type2app_elm = 268435634
                )
                THEN 1 ELSE 0
            END AS IsClosed
    ) PayFlag

    WHERE 
	 EXISTS (
    SELECT 1 
    FROM TBL_LHS_CHARGES lc 
    WHERE lc.lhs_chrg_det2lhs_head = a.row_id
      AND ISNULL(lc.amount,0) > 0
) and 
   
        a.lhs_org_br2branch <> @nLoginBranch and  @nLoginBranch  <>-1  and @nLoginBranch is not null
        AND (a.lhs_type2app_list_elm <> @nLhsTypeRowId OR a.lhs_type2app_list_elm IS NULL)
        AND (a.lhs_type2app_list_elm <> @nLhsTypeRowIdFleet)
        --AND ISNULL(lc.amount,0) > 0

       
        AND (
            (@lIsShowOpenLhsList = 1 AND PayFlag.IsClosed = 0)  
            OR
            (@lIsShowOpenLhsList = 0 AND PayFlag.IsClosed = 1)   
        )

       
        AND (
            @sUmbrellaSearchText = '%'
            OR a.lhs_no LIKE @sUmbrellaSearchText
            OR d.rto_no LIKE @sUmbrellaSearchText
        )

       
        AND (@fromDate IS NULL OR CAST(a.create_dt AS DATE) >= CAST(@fromDate AS DATE))
        AND (@toDate IS NULL OR CAST(a.create_dt AS DATE) <= CAST(@toDate AS DATE))

    ORDER BY a.create_dt DESC;



	
END

/*
	exec lgt_sp_getLhsList	@nLoginBranch = 268435724, @sUmbrellaSearchText = '%MH12%',	@lIsShowOpenLhsList = 0;
*/


--select lhs_type2app_list_elm,load_type2app_list_elm,* from tbl_lhs_head where lhs_no='2639005740'
--select * from TBL_APP_LIST_ELM where row_id=268568666
