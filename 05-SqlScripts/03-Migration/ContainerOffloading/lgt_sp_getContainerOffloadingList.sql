IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_getContainerOffloadingList')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_getContainerOffloadingList;
END
GO

-- lgt_sp_getContainerOffloadingList @sFromDate = '2026-11-01', @sToDate = '2026-11-18'
CREATE PROCEDURE lgt_sp_getContainerOffloadingList
(
    @sFromDate NVARCHAR(20) = NULL,      
    @sToDate   NVARCHAR(20) = NULL       
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @dFrom DATE;
    DECLARE @dTo DATE;

    
    SET @dFrom = TRY_CONVERT(DATE, NULLIF(LTRIM(RTRIM(@sFromDate)), ''), 23);
    SET @dTo   = TRY_CONVERT(DATE, NULLIF(LTRIM(RTRIM(@sToDate)), ''), 23);

    SELECT h.row_id AS RowId,
           ISNULL(lr.LrNos, '') AS LR_Nos,
           ISNULL(cn.ContainerNos, '') AS Container_Nos,
           ISNULL(dm.DriverMobileNos, '') AS Driver_Mobile_Nos,
           ISNULL(fl.FileNames, '') AS File_Names,
           ISNULL(h.remarks, '') AS Remarks,
           ISNULL(CONVERT(VARCHAR(10), h.validity_date, 23), '') AS Validity_Date,
           ISNULL(CONVERT(VARCHAR(10), h.create_dt, 23), '') AS [Date]
    FROM tbl_container_head h WITH (NOLOCK)
    OUTER APPLY (
        SELECT STUFF((SELECT DISTINCT N', ' + CONVERT(NVARCHAR(50), l.lr_id)
                      FROM tbl_container_details d WITH (NOLOCK)
                      INNER JOIN tbl_lr_head l WITH (NOLOCK) ON l.row_id = d.lr_no2lr_head
                      WHERE d.containerdocument2_container = h.row_id
                      FOR XML PATH(N''), TYPE).value(N'.', N'NVARCHAR(MAX)'), 1, 2, N'') AS LrNos
    ) lr
    OUTER APPLY (
        SELECT STUFF((SELECT DISTINCT N', ' + CONVERT(NVARCHAR(100), d.container_no)
                      FROM tbl_container_details d WITH (NOLOCK)
                      WHERE d.containerdocument2_container = h.row_id
                        AND NULLIF(LTRIM(RTRIM(d.container_no)), N'') IS NOT NULL
                      FOR XML PATH(N''), TYPE).value(N'.', N'NVARCHAR(MAX)'), 1, 2, N'') AS ContainerNos
    ) cn
    OUTER APPLY (
        SELECT STUFF((SELECT DISTINCT N', ' + CONVERT(NVARCHAR(50), d.driver_mobile_no)
                      FROM tbl_container_details d WITH (NOLOCK)
                      WHERE d.containerdocument2_container = h.row_id
                        AND NULLIF(LTRIM(RTRIM(d.driver_mobile_no)), N'') IS NOT NULL
                      FOR XML PATH(N''), TYPE).value(N'.', N'NVARCHAR(MAX)'), 1, 2, N'') AS DriverMobileNos
    ) dm
    OUTER APPLY (
        SELECT STUFF((SELECT DISTINCT N', ' + a.filename
                      FROM tbl_container_attachments a WITH (NOLOCK)
                      WHERE a.containerattachment2container_head = h.row_id
                        AND NULLIF(LTRIM(RTRIM(a.filename)), N'') IS NOT NULL
                      FOR XML PATH(N''), TYPE).value(N'.', N'NVARCHAR(MAX)'), 1, 2, N'') AS FileNames
    ) fl
    WHERE (@dFrom IS NULL OR CAST(h.create_dt AS DATE) >= @dFrom)
      AND (@dTo IS NULL OR CAST(h.create_dt AS DATE) <= @dTo)
    ORDER BY h.create_dt DESC, h.row_id DESC;
END
GO