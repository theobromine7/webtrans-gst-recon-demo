CREATE  or alter PROCEDURE dbo.lgt_sp_GetVasuliLRList    
(    
      @nEntityRowId BIGINT   -- This is tbl_branchvasuli.row_id    
)    
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    SELECT    
          -- LR No    
  lr.lr_id as LrHead_Text,  
  lr.row_id as LrHead_Code,  
    
        FORMAT(lr.creation_dt, 'dd-MM-yyyy') AS LrDate,    
    
        -- Consignor / Consignee    
        bc1.cust_name AS ConsignorName,    
        bc2.cust_name AS ConsigneeName,    
    
        -- From & To Branch    
        br1.branch_name AS LrFromBranch_Text,    
        br2.branch_name AS LrToBranch_Text,    
    
        -- Qty / Weight    
        lr.lr_total_qty AS LrQuantity,    
        lr.lr_total_weight AS LrWeight,    
    
        -- Pay Type    
        pay.name AS PayType,    
    
        -- LR Status    
        st.name AS LrStatus,    
    
        -- Amount    
        lr.grand_total,
		lr.grand_total as Amount
    
    FROM tbl_branchvasuli_det AS d    
    
    -- FK to LR Head    
    INNER JOIN tbl_lr_head AS lr    
            ON lr.row_id = d.branchvas_det2lr_head    
    
    -- Consignor / Consignee    
    LEFT JOIN tbl_bus_cust AS bc1    
            ON bc1.row_id = lr.lr_cor2bc_cust    
    
    LEFT JOIN tbl_bus_cust AS bc2    
            ON bc2.row_id = lr.lr_con2bc_cust    
    
    -- Branches    
    LEFT JOIN tbl_branch AS br1    
            ON br1.row_id = lr.lr_frm2branch    
    
    LEFT JOIN tbl_branch AS br2    
            ON br2.row_id = lr.lr_to2branch    
    
    -- PayType    
    LEFT JOIN tbl_app_list_elm AS pay    
            ON pay.row_id = lr.lr_payment_type2app_elm    
    
    -- LR Status    
    LEFT JOIN tbl_app_list_elm AS st    
            ON st.row_id = lr.lr_state2app_elm    
    
    -- Main filter    
    WHERE d.branchvas_det2branchvasuli = @nEntityRowId;    
END; 
--268477430
--exec lgt_sp_GetVasuliLRList 268477430