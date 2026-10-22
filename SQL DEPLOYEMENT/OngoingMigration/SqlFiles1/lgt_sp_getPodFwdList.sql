-- "{\"FromDate\":\"2026-02-01\",\"ToDate\":\"2026-04-01\",\"sUmbrellaSearchText\":\"%%\",\"bShowReceived\":\"true\"}
--  lgt_sp_getPodFwdList  '2026-02-01', '2026-04-01',268436333,268435552 ,'%%',1

 

IF EXISTS (SELECT 1 
           FROM sys.objects 
           WHERE LOWER(name) = 'lgt_sp_getpodfwdlist' 
           AND type = 'P')
BEGIN
    DROP PROCEDURE dbo.lgt_sp_getPodFwdList;
END
GO

CREATE PROCEDURE dbo.lgt_sp_getPodFwdList
(
    @FromDate DATE = NULL,                                                                                                                      
    @ToDate DATE = NULL, 
    @nLoginBranch INT, 
    @nLoginUser INT = 0, 
    @sUmbrellaSearchText NVARCHAR(100) = NULL,    
    @bShowReceived BIT      -- 0 = Open POD, 1 = Closed POD
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1000)
        h.row_id AS RowId,
        ISNULL(h.podfwd_no, '') AS PodFwdNo,
        h.st_date AS StartDate,
        ISNULL(h.forwarded, 0) AS Forwarded,
        ISNULL(h.received, 0) AS Received,
        h.ut_date AS UpdatedDate,

        fb.branch_name AS FromBranch,
        tb.branch_name AS ToBranch,

        (ISNULL(c1.fname, '') + ' ' + ISNULL(c1.mname, '')) AS Sender,
        (ISNULL(c2.fname, '') + ' ' + ISNULL(c2.mname, '')) AS Receiver

    FROM dbo.TBL_POD_FORWARDED_HEAD h
    LEFT JOIN dbo.tbl_branch fb ON fb.row_id = h.pod_frm2branch
    LEFT JOIN dbo.tbl_branch tb ON tb.row_id = h.pod_to2branch
    LEFT JOIN dbo.tbl_contact c1 ON c1.row_id = h.sender2contact
    LEFT JOIN dbo.tbl_contact c2 ON c2.row_id = h.receiver2contact

    WHERE
        -- Only forwarded records
        (h.forwarded = 1 OR h.forwarded IS NULL)

        -- Open / Closed filter (MAIN FIX)
        AND h.received = @bShowReceived

        -- Branch filter
        AND h.created_branch = @nLoginBranch

        -- Search filter (clean handling)
        AND (
            @sUmbrellaSearchText IS NULL 
            OR @sUmbrellaSearchText = ''
            OR h.podfwd_no LIKE '%' + @sUmbrellaSearchText + '%'
           -- OR h.courier_id LIKE '%' + @sUmbrellaSearchText + '%'
           -- OR fb.branch_name LIKE '%' + @sUmbrellaSearchText + '%'
           -- OR tb.branch_name LIKE '%' + @sUmbrellaSearchText + '%'
        )

        -- Date filter (FIXED for datetime issue)
        AND (@FromDate IS NULL OR h.fwd_date >= @FromDate)
        AND (@ToDate IS NULL OR h.fwd_date < DATEADD(DAY, 1, @ToDate))

    ORDER BY h.st_date DESC;
END
GO