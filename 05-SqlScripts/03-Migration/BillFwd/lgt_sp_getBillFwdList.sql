IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = 'lgt_sp_getbillfwdlist'
    AND type = 'P'
)
BEGIN
    DROP PROCEDURE dbo.lgt_sp_getBillFwdList;
END
GO

CREATE PROCEDURE dbo.lgt_sp_getBillFwdList
(
    @FromDate DATE = NULL,
    @ToDate DATE = NULL,
    @nLoginBranch INT = 0,
    @nLoginUser INT = 0,
    @sUmbrellaSearchText NVARCHAR(100) = NULL,
    @bShowReceived BIT = 0
)
AS
BEGIN

    SET NOCOUNT ON;

    SELECT TOP (1000)

        h.row_id AS RowId,
        ISNULL(h.billfwd_no,'') AS BillFwdNo,
        h.st_date AS StartDate,
        ISNULL(h.forwarded,0) AS Forwarded,
        ISNULL(h.received,0) AS Received,
        h.ut_date AS UpdatedDate,

        ISNULL(fb.branch_name,'') AS FromBranch,
        ISNULL(tb.branch_name,'') AS ToBranch,

        ISNULL(h.courier_name,'') AS BillSentVia,
        ISNULL(h.courier_id,'') AS TrackingNo,

        (ISNULL(c1.fname,'') + ' ' + ISNULL(c1.mname,'')) AS Sender,
        (ISNULL(c2.fname,'') + ' ' + ISNULL(c2.mname,'')) AS Receiver

  FROM dbo.TBL_BILL_FORWARDED_HEAD h

    LEFT JOIN dbo.tbl_branch fb
        ON fb.row_id = h.bill_frm2branch

    LEFT JOIN dbo.tbl_branch tb
        ON tb.row_id = h.bill_to2branch

    LEFT JOIN dbo.tbl_contact c1
        ON c1.row_id = h.sender2contact

    LEFT JOIN dbo.tbl_contact c2
        ON c2.row_id = h.receiver2contact

    WHERE

        (
            (@bShowReceived = 0 AND ISNULL(h.forwarded,0) = 0)
            OR
            (@bShowReceived = 1 AND ISNULL(h.forwarded,0) = 1)
        )

        AND
        (
            @FromDate IS NULL
            OR CAST(h.st_date AS DATE) >= @FromDate
        )

        AND
        (
            @ToDate IS NULL
            OR CAST(h.st_date AS DATE) <= @ToDate
        )

        AND
        (
            @sUmbrellaSearchText IS NULL
            OR h.billfwd_no LIKE '%' + @sUmbrellaSearchText + '%'
            OR h.courier_id LIKE '%' + @sUmbrellaSearchText + '%'
            OR fb.branch_name LIKE '%' + @sUmbrellaSearchText + '%'
            OR tb.branch_name LIKE '%' + @sUmbrellaSearchText + '%'
        )
		 AND
        (
            h.bill_frm2branch = @nLoginBranch
           
        )
		
    ORDER BY h.st_date DESC;

END
GO