IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getBillSummaryReport') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getBillSummaryReport;
END
GO

-- [lgt_sp_getBillSummaryReport] '%',-1,'-1','',''                             -- no date filter (empty dates = not supplied), all parties
-- [lgt_sp_getBillSummaryReport] '%',-1,'-1','2026-04-01','2026-10-16'          -- bills created from 01-Apr-2026 to 16-Oct-2026 (both days included)
-- [lgt_sp_getBillSummaryReport] '%',-1,'500001,500002','',''                   -- multiple parties (comma separated row ids)
CREATE PROCEDURE [dbo].[lgt_sp_getBillSummaryReport]
    @sUmbrellaSearchText varchar(30),
    @TransportMode int = -1,
    @party varchar(4000) = '-1',   -- comma separated customer row ids; '-1' / empty = all parties
    @fromDate datetime = null,
    @toDate datetime = null
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @CREDITINVOICE int;
    SELECT @CREDITINVOICE = ISNULL(row_id, 0) 
    FROM tbl_app_list_elm WITH (NOLOCK) 
    WHERE elm_ref = 'CREDITINVOICE';

    /* Date filter values: NULL and <= 1900-01-01 are treated as not supplied */
    DECLARE @dFrom date = CASE 
        WHEN @fromDate IS NULL OR @fromDate <= '19000101' THEN NULL 
        ELSE CAST(@fromDate AS date) 
    END;

    DECLARE @dToNextDay date = CASE 
        WHEN @toDate IS NULL OR @toDate <= '19000101' THEN NULL 
        ELSE DATEADD(DAY, 1, CAST(@toDate AS date)) 
    END;

    SELECT TOP 1000
        ISNULL(a.row_id, 0) AS RowId,
        ISNULL(a.challen_id, '') AS InvoiceNo,

        ISNULL(a.total_amount, 0) AS TaxableAmount,
        ISNULL(a.CGST, 0) + ISNULL(a.SGST, 0) + ISNULL(a.IGST, 0) + ISNULL(a.UGST, 0) AS GstCalculation,
        ISNULL(a.grand_Total, 0) AS TotalAmount,
        
        -- Customer Bill Report Name safely retrieved from join
        ISNULL(bc.Bill_Report_Name, '') AS PrintPath,
        
        -- Multi-address GST number
        ISNULL(PBA.GST_NO, '') AS PartyGstNo,
        
        -- Transport Mode name
        ISNULL(elm.name, '') AS TransportMode,
        
        -- Date formatted safely; returns empty string if create_dt is null
        ISNULL(FORMAT(a.create_dt, 'dd/MM/yyyy'), '') AS CreateDate,

        -- Concatenation of Customer Name + Note (prevents NULL wipeout)
        ISNULL(bc.cust_name, '') + ISNULL(bc.note, '') AS CustomerName,
        
        -- App status details
        ISNULL(c.name, '') AS Status,
        ISNULL(c.elm_ref, '') AS StatusRef

    FROM TBL_CHALLEN_HEAD_SALES a WITH (NOLOCK)
        LEFT OUTER JOIN tbl_app_list_elm c WITH (NOLOCK) 
            ON ISNULL(a.chal_status, 0) = c.row_id
        LEFT JOIN TBL_BUS_CUST bc WITH (NOLOCK) 
            ON bc.row_id = a.chal_for2bus_cust
        LEFT JOIN TBL_Multi_ADDRESS PBA WITH (NOLOCK) 
            ON PBA.address2bus_cust = bc.row_id
        LEFT JOIN tbl_app_list_elm elm WITH (NOLOCK) 
            ON elm.row_id = a.transport_mode2app_elm
    WHERE
        (
            ISNULL(@sUmbrellaSearchText, '%') = '%'
            OR a.challen_id LIKE '%' + @sUmbrellaSearchText + '%'
            OR EXISTS (
                SELECT 1
                FROM TBL_CHALLEN_DETAILS_SALES b WITH (NOLOCK)
                INNER JOIN TBL_LR_HEAD lrh WITH (NOLOCK)
                    ON b.chal_for2challr_head = lrh.row_id
                WHERE b.chal_for2chal_head = a.row_id
                AND lrh.lr_id LIKE '%' + @sUmbrellaSearchText + '%'
            )
        )
        AND (@TransportMode = -1 OR a.transport_mode2app_elm = @TransportMode)
        AND (
            ISNULL(@party, '-1') IN ('-1', '')
            OR CHARINDEX(',' + CAST(a.chal_for2bus_cust AS varchar(20)) + ',', ',' + REPLACE(@party, ' ', '') + ',') > 0
        )
        AND (@dFrom IS NULL OR a.create_dt >= @dFrom)
        AND (@dToNextDay IS NULL OR a.create_dt < @dToNextDay)
    ORDER BY a.row_id DESC;

END;
GO