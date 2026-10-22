
    

	select * from TBL_BRANCH_VASULI
CREATE or alter  PROCEDURE lgt_sp_SelectLrListAvailableForLhs(    
    @nTopRows INT = 200,    
    @sUserSearchText VARCHAR(30) = '',    
    @sUmbrellaSearchText VARCHAR(30) = '',    
    @sExcludeRowIds VARCHAR(2000) = NULL,    
    @sCurrBranchRowId VARCHAR(15),    
    @sVehicleRowId VARCHAR(15) = NULL,    
    @sVehicleVendor VARCHAR(15) = NULL    
)    
AS    
BEGIN    
    SET NOCOUNT ON;    

SELECT TOP (@nTopRows)    
        a.row_id AS Code,    
        a.lr_id AS Text,    
        FORMAT(a.entry_date, 'yyyy-MM-dd') AS LrDate,    
        a.consignor_name AS ConsignorName,    
        a.consignee_name AS ConsigneeName, 
		
    
        CAST(a.lr_frm2branch AS VARCHAR) AS LrFromBranch_Code,    
        (SELECT branch_name FROM tbl_branch WHERE row_id = a.lr_frm2branch) AS LrFromBranch_Text,    
    
        CAST(a.lr_to2branch AS VARCHAR) AS LrToBranch_Code,    
        (SELECT branch_name FROM tbl_branch WHERE row_id = a.lr_to2branch) AS LrToBranch_Text,    
    a2.name as PayType,
        a.lr_total_qty AS LrQuantity,    
        a.lr_total_weight AS LrWeight,    
        d.rto_no AS VehicleNo,
		a.grand_total as GrandTotal,
        b.elm_ref AS LrStatus, 
		b.row_id AS LrStatusCode,
        FORMAT(GETDATE(), 'yyyy-MM-dd') AS LinkedDate 

    
    FROM tbl_lr_head a    
        LEFT JOIN tbl_app_list_elm b ON a.lr_ops_status2app_elm = b.row_id    
        LEFT JOIN tbl_vehicle_master d ON a.lr_vehicle2vehicle = d.row_id 
		LEFT JOIN tbl_app_list_elm a2 ON a2.row_id=a.lr_payment_type2app_elm
		LEFT JOIN tbl_GDM_ewaybills
		
    
    WHERE a.lr_created_at2branch = CAST(@sCurrBranchRowId AS INT)    
        AND (a.lr_vehicle2vehicle = CAST(@sVehicleRowId AS INT) OR @sVehicleRowId IS NULL)    
           
        AND b.elm_ref NOT IN ('DELIVERED', 'CANCELLED','LINK_TO_TRANSFER')    
           
        AND ( @sUserSearchText = ''     
              OR a.cust_lr_id LIKE '%' + @sUserSearchText + '%'     
              OR a.consignor_name LIKE '%' + @sUserSearchText + '%'     
              OR a.consignee_name LIKE '%' + @sUserSearchText + '%' )    
    
    ORDER BY a.row_id DESC;    
    
    EXIT_PROC:    
END; 