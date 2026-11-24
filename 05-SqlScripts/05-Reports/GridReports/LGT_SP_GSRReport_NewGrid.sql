

/*
    GSTR report at Credit Invoice grain.

    Replaces the LR-based implementation which returned TBL_LR_HEAD.LR_ID as BillNo.
    One row is returned per Credit Invoice and GST rate. The parameter contract is
    unchanged so GstrreportComponent can continue calling this procedure directly.
*/
CREATE OR ALTER PROCEDURE [dbo].[LGT_SP_GSRReport_NewGrid]
    @frombranchId varchar(max) = '',
    @FromDate datetime,
    @ToDate datetime,
    @nLoginBranch int = NULL,
    @nLoginUser int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @FromDate IS NULL OR @ToDate IS NULL OR CONVERT(date, @FromDate) > CONVERT(date, @ToDate)
    BEGIN
        THROW 51000, 'From Date and To Date are required, and From Date cannot be after To Date.', 1;
    END;

    DECLARE @FromDateInclusive date = CONVERT(date, @FromDate);
    DECLARE @ToDateExclusive date = DATEADD(day, 1, CONVERT(date, @ToDate));

    DECLARE @Branches table
    (
        branch_row_id int NOT NULL PRIMARY KEY
    );

    INSERT INTO @Branches (branch_row_id)
    SELECT DISTINCT TRY_CONVERT(int, LTRIM(RTRIM(value)))
    FROM STRING_SPLIT(ISNULL(@frombranchId, ''), ',')
    WHERE NULLIF(LTRIM(RTRIM(value)), '') IS NOT NULL
      AND TRY_CONVERT(int, LTRIM(RTRIM(value))) IS NOT NULL;

    ;WITH BillDetail AS
    (
        SELECT
            d.chal_for2chal_head AS bill_row_id,
            CONVERT(decimal(18, 4), ISNULL(d.Rate, 0)) AS gst_rate,
            SUM(CONVERT(decimal(19, 4), ISNULL(d.CGST, 0))) AS CGST,
            SUM(CONVERT(decimal(19, 4), ISNULL(d.SGST, 0))) AS SGST,
            SUM(CONVERT(decimal(19, 4), ISNULL(d.IGST, 0))) AS IGST,
            SUM(CONVERT(decimal(19, 4), ISNULL(d.UGST, 0))) AS UGST,
            SUM(CONVERT(decimal(19, 4), ISNULL(d.Discount, 0))) AS Discount,
            SUM(CONVERT(decimal(19, 4), ISNULL(d.TDS, 0))) AS TDS,
            SUM
            (
                CONVERT(decimal(19, 4), ISNULL(d.grand_Total, 0))
                - CONVERT(decimal(19, 4), ISNULL(d.CGST, 0))
                - CONVERT(decimal(19, 4), ISNULL(d.SGST, 0))
                - CONVERT(decimal(19, 4), ISNULL(d.IGST, 0))
                - CONVERT(decimal(19, 4), ISNULL(d.UGST, 0))
            ) AS Taxable_Value,
            SUM(CONVERT(decimal(19, 4), ISNULL(d.grand_Total, 0))) AS Grand_Total
        FROM dbo.TBL_CHALLEN_DETAILS_SALES AS d
        GROUP BY
            d.chal_for2chal_head,
            CONVERT(decimal(18, 4), ISNULL(d.Rate, 0))
    ),
    CreditInvoice AS
    (
        SELECT
            h.row_id AS bill_row_id,
            h.challen_id AS BillNo,
            h.create_dt AS BillDate,
            COALESCE(v.vmaster2branch, h.chal_createdby2branch) AS bill_branch_id,
            h.chal_for2bus_cust AS party_id,
            h.part2state AS bill_party_state_id,
            h.partygstno AS header_party_gstin,
            h.hsnsac_no AS SAC,
            h.chal_sale_sub_type,
            h.inv_status2app_elm,
            h.chal_status,
            v.voucher_no,
            v.doc_num,
            v.vch_date,
            v.vch_remarks
        FROM dbo.TBL_CHALLEN_HEAD_SALES AS h
        INNER JOIN dbo.TBL_APP_LIST_ELM AS invoice_type
            ON invoice_type.row_id = h.chal_type2app_elm
           AND UPPER(invoice_type.elm_ref) = 'CREDITINVOICE'
        LEFT JOIN dbo.TBL_APP_LIST_ELM AS bill_status
            ON bill_status.row_id = h.chal_status
        OUTER APPLY
        (
            SELECT TOP (1)
                vm.vmaster2branch,
                vm.voucher_no,
                vm.doc_num,
                vm.vch_date,
                vm.vch_remarks
            FROM dbo.TBL_VMASTER AS vm
            WHERE vm._f_row_id = h.row_id
            ORDER BY
                CASE
                    WHEN vm.doc_num = h.challen_id OR vm.voucher_no = h.challen_id THEN 0
                    ELSE 1
                END,
                vm.row_id DESC
        ) AS v
        WHERE h.create_dt >= @FromDateInclusive
          AND h.create_dt < @ToDateExclusive
          AND UPPER(ISNULL(bill_status.elm_ref, '')) NOT IN
              ('REVERT', 'REVERTED', 'CANCELLED', 'CANCELED')
          AND
          (
              NOT EXISTS (SELECT 1 FROM @Branches)
              OR EXISTS
              (
                  SELECT 1
                  FROM @Branches AS selected_branch
                  WHERE selected_branch.branch_row_id = COALESCE(v.vmaster2branch, h.chal_createdby2branch)
              )
          )
    )
    SELECT
        ROW_NUMBER() OVER
        (
            ORDER BY invoice.BillDate, invoice.BillNo, detail.gst_rate, invoice.bill_row_id
        ) AS Sr_No,
        ISNULL(invoice.BillNo, '') AS BillNo,
        invoice.BillDate AS BillDate,
        ISNULL(party_state.state_name, '') AS Party_State,
        ISNULL(branch_state.state_name, '') AS Bill_From_State,
        ISNULL(branch.branch_name, '') AS Bill_From_Branch,
        COALESCE(NULLIF(branch_address.gst_no, ''), NULLIF(state_gstin.GSTIN, ''), '') AS Bill_GSTIn,
        ISNULL(party.cust_name, '') AS Party_Name,
        ISNULL(party_type.name, '') AS prtytype,
        COALESCE(NULLIF(invoice.header_party_gstin, ''), NULLIF(party.billing_party_gst_no, ''), '') AS Party_GSTIn,
        ISNULL(detail.Grand_Total, 0) AS Invoice_Value,
        ISNULL(invoice.SAC, '') AS sac,
        CONVERT(decimal(18, 4), 0) AS gstrate1,
        'Yes' AS rcm,
        ISNULL(detail.gst_rate, 0) AS gstrate,
        ISNULL(detail.CGST, 0) AS CGST,
        ISNULL(detail.SGST, 0) AS SGST,
        ISNULL(detail.IGST, 0) AS IGST,
        ISNULL(detail.UGST, 0) AS UGST,
        COALESCE(invoice_status.name, bill_status.name, '') AS BillStatus,
        'CREDIT INVOICE' AS BillType,
        COALESCE(NULLIF(invoice.voucher_no, ''), NULLIF(invoice.doc_num, ''), invoice.BillNo, '') AS VchNo,
        invoice.vch_date AS VchDate,
        '' AS auxi_no,
        ISNULL(detail.Discount, 0) AS Discount,
        ISNULL(detail.Taxable_Value, 0) AS Taxable_Value,
        ISNULL(detail.Grand_Total, 0) AS Grand_Total,
        ISNULL(detail.TDS, 0) AS TDS,
        ISNULL(invoice.vch_remarks, '') AS Narration
    FROM CreditInvoice AS invoice
    INNER JOIN BillDetail AS detail
        ON detail.bill_row_id = invoice.bill_row_id
    LEFT JOIN dbo.TBL_BRANCH AS branch
        ON branch.row_id = invoice.bill_branch_id
    LEFT JOIN dbo.TBL_ADDRESS AS branch_address
        ON branch_address.row_id = branch.br_primary_add2address
    LEFT JOIN dbo.TBL_STATE AS branch_state
        ON branch_state.row_id = branch_address.address2state
    OUTER APPLY
    (
        SELECT TOP (1) state_data.GSTIN
        FROM dbo.TBL_STATEWISEUSERDATA AS state_data
        WHERE state_data.STATEROW_ID = branch_state.row_id
        ORDER BY state_data.id DESC
    ) AS state_gstin
    LEFT JOIN dbo.TBL_BUS_CUST AS party
        ON party.row_id = invoice.party_id
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS party_type
        ON party_type.row_id = party.bc_type2app_elm
    LEFT JOIN dbo.TBL_ADDRESS AS party_address
        ON party_address.row_id = party.bc2primary_addr
    LEFT JOIN dbo.TBL_STATE AS party_state
        ON party_state.row_id = COALESCE(invoice.bill_party_state_id, party_address.address2state)
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS invoice_status
        ON invoice_status.row_id = invoice.inv_status2app_elm
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS bill_status
        ON bill_status.row_id = invoice.chal_status
    ORDER BY
        invoice.BillDate,
        invoice.BillNo,
        detail.gst_rate,
        invoice.bill_row_id;
END;
GO

