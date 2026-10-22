IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_TdsReport') AND type = 'P')
BEGIN
    DROP PROCEDURE dbo.lgt_sp_TdsReport ;
END
GO


--     EXEC dbo.lgt_sp_TdsReport  @FromDate = '2024-04-01',  @ToDate   = '2026-10-15';


CREATE PROCEDURE dbo.lgt_sp_TdsReport
    @FromDate DATETIME,
    @ToDate   DATETIME
AS
BEGIN
    SET NOCOUNT ON;

    -- Date Validation
    IF @FromDate IS NULL OR @ToDate IS NULL
    BEGIN
        RAISERROR('From Date and To Date are required.', 16, 1);
        RETURN;
    END;

    IF @FromDate > @ToDate
    BEGIN
        RAISERROR('From Date cannot be later than To Date.', 16, 1);
        RETURN;
    END;

    SELECT
        ISNULL(lhs.create_dt, GETDATE()) AS ReportDate,
        ISNULL(vendor.cust_name, '') AS VendorName,
        ISNULL(vendor.pan, '') AS PanNo,
        ISNULL(vendor.tds_per, 0) AS DeductionRate,
        CAST(ISNULL(charge.NetAmt, 0) AS DECIMAL(18, 2)) AS NetAmt,
        ISNULL(tdsCharge.TdsAmount, 0) AS TdsAmount,
        '194C' AS Section,
        '1023' AS CodeNo,
        ISNULL(lhs.lhs_no,'') AS MemoNo,
        ISNULL(lhs.create_dt,'') AS MemoDate

    FROM dbo.tbl_lhs_head AS lhs
    LEFT JOIN dbo.tbl_bus_cust AS vendor ON vendor.row_id = lhs.lhs_veh_vendor2bus_cust
    LEFT JOIN dbo.tbl_tds_master AS tds  ON tds.row_id = vendor.tds2tds_mastr
    LEFT JOIN dbo.tbl_tds_nature AS nature ON nature.row_id = tds.tds_master2tds_nature
    LEFT JOIN dbo.tbl_ledgers AS ledger ON ledger.row_id = nature.tds_nature2ledger
    LEFT JOIN dbo.tbl_chrg_head AS tdsChargeHead ON tdsChargeHead.chrg_code = '@TDS'
    OUTER APPLY
    (
        SELECT
            ISNULL(SUM(charge.amount), 0) AS TdsAmount
        FROM dbo.tbl_lhs_charges AS charge
        WHERE charge.lhs_chrg_det2lhs_head = lhs.row_id
          AND charge.lhs_chrg_hd2chrg_hd = tdsChargeHead.row_id
    ) AS tdsCharge
    OUTER APPLY
    (
        SELECT
            ISNULL(SUM(charge.amount), 0) AS NetAmt
        FROM dbo.tbl_lhs_charges AS charge
        INNER JOIN dbo.tbl_chrg_head AS chargeHead
            ON chargeHead.row_id = charge.lhs_chrg_hd2chrg_hd
        WHERE charge.lhs_chrg_det2lhs_head = lhs.row_id
          AND chargeHead.chrg_code NOT IN ('@ADV', '@BAL', '@TDS')
    ) AS charge
    WHERE lhs.create_dt >= @FromDate
      AND lhs.create_dt < DATEADD(DAY, 1, @ToDate)
    ORDER BY lhs.create_dt, lhs.lhs_no;
END;
GO