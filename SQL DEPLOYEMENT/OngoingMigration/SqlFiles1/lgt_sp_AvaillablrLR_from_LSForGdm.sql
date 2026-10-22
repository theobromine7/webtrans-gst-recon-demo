 if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_AvaillablrLR_from_LSForGdm') and type = 'P')
	drop procedure lgt_sp_AvaillablrLR_from_LSForGdm;	
	
go	
create PROCEDURE [dbo].lgt_sp_AvaillablrLR_from_LSForGdm
(
    @nLsRowId VARCHAR(MAX),
    @nLoginBranch INT = NULL,
    @nLoginUser INT = NULL
)
AS
BEGIN TRY

    SELECT
        a.row_id AS Code,
        a.lr_id AS Text,
        CAST(a.creation_dt AS VARCHAR(10)) AS LrCreatedDate,
        b.elm_ref AS LrStatus,
        d.branch_name AS LrToBranch,
        e.cust_name AS LrConsignor,
        f.cust_name AS LrConsignee,
        a.invoice_value AS LrInvoiceValue,
        a.grand_total AS LrAmount,
        a.lr_total_qty AS LrTotalQuantity,
        a.lr_total_weight AS LrTotalWeight,
        (SELECT name FROM tbl_area WHERE row_id = a.lr_del_area2area) AS LrDeliveryArea,
        a.lr_payment_type2app_elm AS LrPaymentType_Code,
        (SELECT name FROM tbl_app_list_elm WHERE row_id = a.lr_payment_type2app_elm) AS LrPaymentType_Text,
        (SELECT name FROM tbl_app_list_elm WHERE row_id = a.lr_del_typ2app_elm) AS LrDeliveryType,
        (SELECT SUM(item_act_wt) FROM tbl_lr_details WHERE lr_details2lr_head = a.row_id) AS LrActualWeight,
        (SELECT SUM(item_qty) FROM tbl_lr_details WHERE lr_details2lr_head = a.row_id) AS LrOrginalQuantity,
        (SELECT SUM(item_charged_wt) FROM tbl_lr_details WHERE lr_details2lr_head = a.row_id) AS LrChargedWeight,
        a.reference_no AS Referenceid

    FROM TBL_LOADINGSHEET_HEAD ls
    INNER JOIN TBL_LOADINGSHEET_DETAILS ld
        ON ld.ls_detail2_ls_head = ls.row_id
    INNER JOIN tbl_lr_head a
        ON ld.ls_detail2lr_head = a.row_id
    INNER JOIN tbl_app_list_elm b
        ON a.lr_ops_status2app_elm = b.row_id
    INNER JOIN tbl_branch d
        ON a.lr_to2branch = d.row_id
    INNER JOIN tbl_bus_cust e
        ON a.lr_con2bc_cust = e.row_id
    INNER JOIN tbl_bus_cust f
        ON a.lr_cor2bc_cust = f.row_id

    WHERE
        ls.row_id IN (
            SELECT CAST(value AS INT)
            FROM STRING_SPLIT(@nLsRowId, ',')
        )
        AND ld.is_exclude <> 0

    ORDER BY a.creation_dt desc;

END TRY
BEGIN CATCH
    DECLARE @ErrMsg NVARCHAR(1000) = ERROR_MESSAGE();
    RAISERROR (@ErrMsg, 16, 1);
END CATCH;
GO



/*
exec lgt_sp_SelectCommonOtherVendor @nTopRows = 400, @sUserSearchText = '%', @sUmbrellaSearchText='',@sExcludeRowIds='';
go
*/
 
 -- lgt_sp_AvaillablrLR_from_LSForGdm '268437575,268437574',123,123

 --lgt_sp_getLoadingSheetEntityGraph 268437575