IF EXISTS (SELECT 1 FROM sys.objects WHERE lower(name) = lower('lgt_sp_getEntityGraphReport_Manager') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getEntityGraphReport_Manager;
END
GO

--     lgt_sp_getEntityGraphReport_Manager 3

CREATE PROCEDURE lgt_sp_getEntityGraphReport_Manager
(
    @nEntityRowId INT 
)
AS
BEGIN
    SET NOCOUNT ON;


    SELECT
        head.row_id,
        head.report_id,
        head.report_type AS Type_Code,
		CASE 
        WHEN head.report_type = 1 THEN 'Report'
        WHEN head.report_type = 2 THEN 'Dashboard'
        ELSE '' 
        END AS Type_Text,

        head.active,
        head.title,
        head.logical_sql_id,
        head.pageload_method_name,
        head.comments,
        head.create_date,
        head.modify_date
    FROM s_report_config head WITH (NOLOCK) 
    WHERE head.row_id = @nEntityRowId;

 
    SELECT 
        sqlcofg.row_id,
        sqlcofg.sql_logical_id,
        sqlcofg.version,
        sqlcofg.active,
        sqlcofg.version_comments,
        sqlcofg.sql_actual_name,
        sqlcofg.sql_type,
        sqlcofg.sql_query,
        sqlcofg.create_date,
        sqlcofg.modify_date
    FROM s_logical_sql_config sqlcofg WITH (NOLOCK)
    INNER JOIN s_report_config h WITH (NOLOCK) ON h.logical_sql_id = sqlcofg.sql_logical_id
    WHERE h.row_id = @nEntityRowId; 

    
    SELECT 
        colmnConfg.row_id,
        colmnConfg.column_config2report,
        colmnConfg.version,
        colmnConfg.active,
        colmnConfg.column_definations,
        colmnConfg.report_unique_column,
        colmnConfg.comments,
        colmnConfg.create_date,
        colmnConfg.modify_date
    FROM s_report_column_config colmnConfg WITH (NOLOCK)
    WHERE colmnConfg.column_config2report = @nEntityRowId; 

END
GO




