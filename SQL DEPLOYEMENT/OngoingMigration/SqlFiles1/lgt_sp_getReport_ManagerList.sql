IF EXISTS(SELECT 1 FROM sys.objects WHERE lower(name) = lower('lgt_sp_getReport_ManagerList') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getReport_ManagerList;
END
GO

  --   lgt_sp_getReport_ManagerList ''

CREATE PROCEDURE lgt_sp_getReport_ManagerList (
    @sUmbrellaSearchText VARCHAR(50)
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 1000 
        c.row_id,
        ISNULL(c.report_id, '') AS ReportId,
       ISNULL(
    CASE 
        WHEN c.report_type = 1 THEN 'Report'
        WHEN c.report_type = 2 THEN 'Dashboard'
    END, ''
    ) AS ReportType,
      --  c.active AS Active,
        -- The CASE statement stands alone here, no 'SELECT' needed
        CASE 
            WHEN c.active = 1 THEN 'Active'
            WHEN c.active = 0 THEN 'In-Active'
            ELSE 'Unknown' 
        END AS Status,
        ISNULL(c.title, '') AS Title,
        ISNULL(c.logical_sql_id, '') AS LogicalSqlId,
        ISNULL(c.pageload_method_name, '') AS PageloadMethodName,
        ISNULL(c.comments, '') AS Comments,
        -- If create_date is a Date type, casting to varchar handles the ISNULL properly
        ISNULL(CAST(c.create_date AS VARCHAR), '') AS CreateDate
    FROM s_report_config c WITH (NOLOCK)
    WHERE 
        ISNULL(@sUmbrellaSearchText, '') = '' 
        OR c.title LIKE '%' + @sUmbrellaSearchText + '%'
    ORDER BY c.row_id DESC;
END;
GO