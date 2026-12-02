          
 if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getCreditInvoiceEntityGraph') and type = 'P')
begin
   drop procedure lgt_sp_getCreditInvoiceEntityGraph;
end

go       
              
   -- [lgt_sp_getCreditInvoiceEntityGraph] 500595136     
 

CREATE  PROCEDURE dbo.lgt_sp_getCreditInvoiceEntityGraph
    @nEntityRowId INT
AS
BEGIN
    SET NOCOUNT ON;

    /* Result set 1: Credit invoice head. */
    SELECT TOP (1)
        a.row_id, a.challen_id, a.create_dt,
        CAST(0 AS bit) AS IsManualInvoiceNo,
        a.chal_for2bus_cust AS Customer_Code,
        a.issez, a.remark,
        a.assigne2contact AS AssignePerson_Code,
        a.party2adress AS PartyAdress_Code,
        (SELECT adr.line1 FROM dbo.TBL_ADDRESS adr WHERE adr.row_id = a.party2adress) AS PartyAdress_Text,
        a.part2state AS PartyState_Code,
        (SELECT st.state_name FROM dbo.TBL_STATE st WHERE st.row_id = a.part2state) AS PartyState_Text,
        a.partygstno, a.attachment_id, a.uploading_count,
        a.invoicetype2applist AS Invoicetype_Code,
        (SELECT elm.name FROM dbo.TBL_APP_LIST_ELM elm WHERE elm.row_id = a.invoicetype2applist) AS Invoicetype_Text,
        ISNULL((SELECT cntc.fname + ' ' + cntc.lname FROM dbo.TBL_CONTACT cntc WHERE cntc.row_id = a.assigne2contact), '') AS AssignePerson_Text,
        (SELECT cust.cust_name FROM dbo.TBL_BUS_CUST cust WHERE cust.row_id = a.chal_for2bus_cust) AS Customer_Text,
        (SELECT cust.Bill_Report_Name FROM dbo.TBL_BUS_CUST cust WHERE cust.row_id = a.chal_for2bus_cust) AS PrintPath,
        a.transport_mode2app_elm AS TransportMode_Code,
        (SELECT elm.name FROM dbo.TBL_APP_LIST_ELM elm WHERE elm.row_id = a.transport_mode2app_elm) AS TransportMode_Text,
        a.roundup, a.total_amount, a.CGST, a.SGST, a.IGST, a.UGST, a.Discount, a.grand_Total,
        a.chal_createdby2branch AS CreatedByBranch_Code,
        (SELECT branch.branch_name FROM dbo.TBL_BRANCH branch WHERE branch.row_id = a.chal_createdby2branch) AS CreatedByBranch_Text,
        a.chal_createdfor2bus_acc AS CreatedForAccount_Code,
        (SELECT acc.name FROM dbo.TBL_BUS_ACC acc WHERE acc.row_id = a.chal_createdfor2bus_acc) AS CreatedForAccount_Text,
        a.chal_createdfor2bus_dept AS CreatedByDept_Code,
        (SELECT dept.name FROM dbo.TBL_BUS_DEPT dept WHERE dept.row_id = a.chal_createdfor2bus_dept) AS CreatedByDept_Text,
        a.chal_createdby2user AS CreatedByUser_Code,
        (SELECT usr.login_id FROM dbo.TBL_USER usr WHERE usr.row_id = a.chal_createdby2user) AS CreatedByUser_Text,
        a.chal_type2app_elm AS CashType_Code,
        (SELECT elm.name FROM dbo.TBL_APP_LIST_ELM elm WHERE elm.row_id = a.chal_type2app_elm) AS CashType_Text,
        ISNULL(a.isFinal, 0) AS isFinal,
        a.IRNNo,
        a.chal_for2billingState AS BillingState_Code,
        (SELECT st.state_name FROM dbo.TBL_STATE st WHERE st.row_id = a.chal_for2billingState) AS BillingState_Text,
        0 AS isAdmin,
        ISNULL(a.chal_status, 0) AS ChalStatus,
        ISNULL(a.isSubmitted, 0) AS isSubmitted
    FROM dbo.TBL_CHALLEN_HEAD_SALES a WITH (NOLOCK)
    WHERE a.row_id = @nEntityRowId;

    /* Result set 2: LR-wise invoice details. */
    SELECT
        detail.row_id, detail.chal_for2chal_head, detail.chal_for2challr_head,
        CAST(lr.creation_dt AS VARCHAR(10)) AS LrDate,
        STUFF((
            SELECT ', ' + ISNULL(CAST(ch.row_id AS NVARCHAR(30)), '') + '|' +
                   ISNULL(ch.title, '') + '|' + ISNULL(CAST(lrc.amount AS NVARCHAR(50)), '')
            FROM dbo.TBL_LR_CHARGES lrc WITH (NOLOCK)
            INNER JOIN dbo.TBL_CHRG_HEAD ch WITH (NOLOCK) ON ch.row_id = lrc.lr_chrg_hd2chrg_hd
            WHERE lrc.lr_chrg_item2lr_head = lr.row_id
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS ChargesDetails,
        (SELECT cust.cust_name + ' (' + ISNULL(cust.note, '') + ')' FROM dbo.TBL_BUS_CUST cust WHERE cust.row_id = lr.lr_con2bc_cust) AS LrConsignee,
        (SELECT cust.cust_name + ' (' + ISNULL(cust.note, '') + ')' FROM dbo.TBL_BUS_CUST cust WHERE cust.row_id = lr.lr_cor2bc_cust) AS LrConsignor,
        lr.lr_payment_type2app_elm AS LrPaymentType_Code,
        lr.row_id AS LrRowId,
        lr.lr_id AS LrText,
        (SELECT elm.name FROM dbo.TBL_APP_LIST_ELM elm WHERE elm.row_id = lr.lr_payment_type2app_elm) AS LrPaymentType_Text,
        detail.BookingAmount, detail.AdditionalCharges, detail.CSAmount,
        detail.grand_Total, detail.Discount,
        ISNULL(detail.CGST, 0) AS CGST,
        ISNULL(detail.SGST, 0) AS SGST,
        ISNULL(detail.IGST, 0) AS IGST,
        ISNULL(detail.last_lr_ops_status2app_elm, 0) AS last_lr_ops_status2app_elm,
        fromBranch.branch_name AS LrFromBranch,
        toBranch.branch_name AS LrToBranch,
        lr.lr_total_qty AS LrQuantity,
        lr.lr_total_weight AS LrWeight
    FROM dbo.TBL_CHALLEN_DETAILS_SALES detail WITH (NOLOCK)
    INNER JOIN dbo.TBL_LR_HEAD lr WITH (NOLOCK) ON lr.row_id = detail.chal_for2challr_head
    LEFT JOIN dbo.TBL_BRANCH toBranch WITH (NOLOCK) ON toBranch.row_id = lr.lr_to2branch
    INNER JOIN dbo.TBL_BRANCH fromBranch WITH (NOLOCK) ON fromBranch.row_id = lr.lr_frm2branch
    WHERE detail.chal_for2chal_head = @nEntityRowId;

    /* Result set 3: Included/excluded invoice charges. */
    SELECT
        charge.row_id, charge.chal_for2chal_head, charge.chal_chrg_bp2app_elm,
        charge.charges_amount, charge.chal_charges2charg_head,
        charge.chal_for2challr_head, charge.is_allow
    FROM dbo.TBL_CHALLEN_CHARGES_SALES charge WITH (NOLOCK)
    WHERE charge.chal_for2chal_head = @nEntityRowId;

    /* Result set 4: Charge-head-wise LR/bill deductions used by edit mode. */
    SELECT
        deduction.row_id,
        deduction.chal_deduction2chal_head,
        deduction.chal_deduction2challr_head,
        deduction.deduction2chrg_head,
        deduction.deduction_amount,
        deduction.deduction_scope,
        deduction.remark,
        chargeHead.title AS ChargeHeadText,
        CASE
            WHEN deduction.deduction_scope = 'BILL' THEN 'Entire Bill'
            ELSE ISNULL(CAST(lr.lr_id AS VARCHAR(100)), CAST(deduction.chal_deduction2challr_head AS VARCHAR(30)))
        END AS LrText
    FROM dbo.TBL_CHALLEN_DEDUCTION_SALES deduction WITH (NOLOCK)
    INNER JOIN dbo.TBL_CHRG_HEAD chargeHead WITH (NOLOCK) ON chargeHead.row_id = deduction.deduction2chrg_head
    LEFT JOIN dbo.TBL_LR_HEAD lr WITH (NOLOCK) ON lr.row_id = deduction.chal_deduction2challr_head
    WHERE deduction.chal_deduction2chal_head = @nEntityRowId
    ORDER BY deduction.row_id;

    /* Result set 5: Attachments retained from the live procedure. */
    SELECT
        attachment.row_id,
        attachment.receipt_attachment2receipt_head,
        attachment.img_name,
        attachment.attachmentid,
        attachment.img_extension,
        attachment.linked_dt
    FROM dbo.TBL_CHALLEN_ATTACHMENT attachment WITH (NOLOCK)
    WHERE attachment.receipt_attachment2receipt_head = @nEntityRowId;
END;
GO
