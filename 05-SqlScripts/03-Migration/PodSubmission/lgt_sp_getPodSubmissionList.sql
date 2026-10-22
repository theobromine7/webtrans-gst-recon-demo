IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = 'lgt_sp_getpodsubmissionlist'
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE dbo.lgt_sp_getPodSubmissionList;
END
GO


CREATE PROCEDURE dbo.lgt_sp_getPodSubmissionList
    @sUmbrellaSearchText NVARCHAR(100) = NULL,
    @nLoginBranch INT = 0,
    @nLoginUser INT = 0,
    @bShowReceived BIT = 0      -- 0 = not submitted, 1 = submitted
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (200)
        h.row_id AS RowId,
        ISNULL(h.pod_submission_no, '') AS PodSubmissionNo,
        h.pod_submission_date AS PodSubmissionDate,      
		isnull(br1.fname,'') AS SubmittedSender,
        isnull(br2.fname,'') AS SubmittedReceive,
        ISNULL(h.is_submitted, 0) AS IsSubmitted,
     
        ISNULL(h.tracking_no, '') AS TrackingNo

    FROM dbo.TBL_POD_SUBMISSION_HEAD h
    LEFT JOIN dbo.TBL_BUS_CUST p1 ON p1.row_id = h.party
	    LEFT JOIN tbl_contact br1 
        ON br1.row_id = h.pod_submitted_sender
    LEFT JOIN tbl_contact br2 
        ON br2.row_id = h.pod_submitted_receiver

    WHERE 
	      h.pod_to2branch = @nLoginBranch
       -- ISNULL(h.is_submitted, 0) = CASE WHEN @bShowReceived = 1 THEN 1 ELSE 0 END

		    --  FILTER BASED ON IsFinal (received column in HEAD)
       AND (
            (@bShowReceived = 1 AND ISNULL(h.is_submitted, 0) = 1)  -- Closed
            OR
            (@bShowReceived = 0 AND ISNULL(h.is_submitted, 0) = 0)  -- Open
        )

        AND (
            @sUmbrellaSearchText IS NULL
            OR h.pod_submission_no LIKE '%' + @sUmbrellaSearchText + '%'
            OR h.tracking_no LIKE '%' + @sUmbrellaSearchText + '%'
            OR p1.cust_name LIKE '%' + @sUmbrellaSearchText + '%'
        )

    ORDER BY h.pod_submission_date DESC;
END;
GO
