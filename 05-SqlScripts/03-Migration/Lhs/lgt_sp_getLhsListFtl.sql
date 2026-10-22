IF EXISTS(SELECT 1 FROM sys.objects WHERE lower(name) = 'lgt_sp_getLhsListFtl' AND type = 'P')
BEGIN
   DROP PROCEDURE lgt_sp_getLhsListFtl;
END
GO

CREATE PROCEDURE lgt_sp_getLhsListFtl
    @nLoginBranch INT,
    @sUmbrellaSearchText VARCHAR(MAX), -- Increased size to handle long comma-separated inputs
    @lIsShowOpenLhsList BIT,
    @fromDate DATETIME = NULL,
    @toDate DATETIME = NULL
AS
BEGIN
    DECLARE @nLhsTypeRowId INT = dbo.rwf_fn_getAppListElmRowId('LHS_TYPE','FTL_LHS');

    SELECT TOP 200
        a.row_id, 
        a.lhs_no, 
        FORMAT(a.create_dt,'dd-MM-yyyy') AS create_dt, 
        a.lhs_type2app_list_elm AS LhsType_Code, 
        (SELECT name FROM tbl_app_list_elm WHERE row_id = a.lhs_type2app_list_elm) AS LhsType_Text,
        a.lhs_curr_br2branch AS CurrentBranch_Code, 
        b.branch_name AS CurrentBranch_Text,
        a.lhs_final_br2branch AS FinalBranch_Code,  
        c.branch_name AS FinalBranch_Text,
        a.lhs_status2app_elm AS Status_Code, 
        e.name AS Status_Text,
        a.load_type2app_list_elm AS LoadType_Code, 
        (SELECT name FROM tbl_app_list_elm WHERE row_id = a.load_type2app_list_elm) AS LoadType_Text,
        a.veh_no2vehicle_master AS VehicleRtoNo_Code, 
        d.rto_no AS VehicleRtoNo_Text,
        a.trip_id,
        a.Tracking_Source,
        a.gps_longitude,
        a.gps_latitude,
        a.lhs_veh_type2vehicle_type AS VehicleType_Code, 
        (SELECT type_id FROM tbl_vehicle_type WHERE row_id = a.lhs_veh_type2vehicle_type) AS VehicleType_Text,
        a.lhs_veh_vendor2bus_cust AS VehicleVendor_Code, 
        (SELECT cust_name FROM tbl_bus_cust WHERE row_id = a.lhs_veh_vendor2bus_cust) AS VehicleVendor_Text,
        
        -- Fetch Comma Separated LR IDs for this LHS
        ISNULL((
            SELECT STRING_AGG(LH.lr_id, ', ')
            FROM tbl_gdm_head GH
            INNER JOIN TBL_GDM_DETAILS GD ON GD.gdm_det2gdm_head = GH.row_id
            INNER JOIN TBL_LR_HEAD LH ON LH.row_id = GD.lr_dispatched2lr_head
            WHERE GH.gdm2lhs_headftl = a.row_id
        ), '') AS LrIds

    FROM 
        tbl_lhs_head a
        INNER JOIN tbl_branch b ON a.lhs_curr_br2branch = b.row_id
        INNER JOIN tbl_branch c ON a.lhs_final_br2branch = c.row_id
        INNER JOIN tbl_vehicle_master d ON a.veh_no2vehicle_master = d.row_id
        INNER JOIN tbl_app_list_elm e ON a.lhs_status2app_elm = e.row_id
    WHERE 
        a.lhs_type2app_list_elm = @nLhsTypeRowId
        AND a.lhs_org_br2branch = @nLoginBranch
        AND 1 = CASE 
                    WHEN (@lIsShowOpenLhsList < 1) AND (e.elm_ref IN ('PARKED','LHS_STATUS_CLOSED')) THEN 1
                    WHEN (@lIsShowOpenLhsList > 0) AND (e.elm_ref NOT IN ('PARKED','LHS_STATUS_CLOSED')) THEN 1  
                    ELSE 0
                END
        AND 1 = CASE
                    WHEN @sUmbrellaSearchText = '%' THEN 1
                    WHEN a.lhs_no LIKE @sUmbrellaSearchText THEN 1
                    WHEN d.rto_no LIKE @sUmbrellaSearchText THEN 1
                    -- Splitting comma inputs into separate values for verification
                    WHEN EXISTS (
                        SELECT 1 
                        FROM tbl_gdm_head GH
                        INNER JOIN TBL_GDM_DETAILS GD ON GD.gdm_det2gdm_head = GH.row_id
                        INNER JOIN TBL_LR_HEAD LH ON LH.row_id = GD.lr_dispatched2lr_head
                        CROSS APPLY STRING_SPLIT(@sUmbrellaSearchText, ',') split
                        WHERE GH.gdm2lhs_headftl = a.row_id 
                        AND (LH.lr_id = LTRIM(RTRIM(split.value)) OR LH.lr_id LIKE LTRIM(RTRIM(split.value)))
                    ) THEN 1
                    ELSE 0
                END     
        AND (@fromDate IS NULL OR CAST(a.create_dt AS DATE) >= CAST(@fromDate AS DATE))
        AND (@toDate IS NULL OR CAST(a.create_dt AS DATE) <= CAST(@toDate AS DATE))
    ORDER BY 
        a.create_dt DESC;
END;
GO




--select * from TBL_LR_HEAD where row_id in (
--select lr_dispatched2lr_head from TBL_GDM_DETAILS where gdm_det2gdm_head 
--in (select row_id from tbl_gdm_head where gdm2lhs_headftl in 
--(
--select row_id from TBL_LHS_HEAD where lhs_no='27MUM000022'
--)
--))
