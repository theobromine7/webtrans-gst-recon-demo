IF EXISTS ( SELECT 1  FROM sys.objects WHERE LOWER(name) = 'lgt_sp_getpodreceivelist'AND type = 'P'
)
BEGIN
    DROP PROCEDURE dbo.lgt_sp_getPodReceiveList;
END
GO

CREATE PROCEDURE dbo.lgt_sp_getPodReceiveList
(
    @nLoginBranch INT, 
    @nLoginUser INT = 0, 
    @sUmbrellaSearchText NVARCHAR(100) = NULL,
    @bShowReceived BIT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1000)
        h.row_id AS RowId,
        ISNULL(h.podfwd_no,'') AS PodFwdNo,
        h.st_date AS StartDate,
        h.forwarded AS Forwarded,
        h.ut_date AS UpdatedDate,
        fb.branch_name AS FromBranch,
        tb.branch_name AS ToBranch,
        ISNULL(h.courier_name,'') AS PodSentVia,
        ISNULL(h.courier_id,'') AS TrackingNo,

        (ISNULL(c1.fname,'') + ' ' + ISNULL(c1.mname,'')) AS Sender,
        (ISNULL(c2.fname,'') + ' ' + ISNULL(c2.mname,'')) AS Receiver,

        --  Use HEAD received flag only
        ISNULL(h.received, 0) AS Received

    FROM dbo.TBL_POD_FORWARDED_HEAD h
    LEFT JOIN dbo.tbl_branch fb ON fb.row_id = h.pod_frm2branch
    LEFT JOIN dbo.tbl_branch tb ON tb.row_id = h.pod_to2branch
    LEFT JOIN dbo.tbl_contact c1 ON c1.row_id = h.sender2contact
    LEFT JOIN dbo.tbl_contact c2 ON c2.row_id = h.receiver2contact

    WHERE 
        h.forwarded = 1
        AND h.pod_to2branch = @nLoginBranch

        --  FILTER BASED ON IsFinal (received column in HEAD)
        AND (
            (@bShowReceived = 1 AND ISNULL(h.received, 0) = 1)  -- Closed
            OR
            (@bShowReceived = 0 AND ISNULL(h.received, 0) = 0)  -- Open
        )

        -- Search filter
        AND (
            @sUmbrellaSearchText IS NULL
            OR h.podfwd_no LIKE '%' + @sUmbrellaSearchText + '%'
            OR h.courier_id LIKE '%' + @sUmbrellaSearchText + '%'
            OR fb.branch_name LIKE '%' + @sUmbrellaSearchText + '%'
            OR tb.branch_name LIKE '%' + @sUmbrellaSearchText + '%'
        )

    ORDER BY h.st_date DESC;
END
GO