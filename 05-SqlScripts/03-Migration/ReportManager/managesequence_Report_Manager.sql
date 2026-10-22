-------------------------------------------------------
-- s_report_config
-------------------------------------------------------
EXEC rwf_sp_create_seq_for_table
    @sTableName = 's_report_config',
    @sSeqName = 'seq_report_config';

IF EXISTS (SELECT 1 FROM dbo.s_report_config)
BEGIN
    DECLARE @MaxReportConfigId BIGINT;
    DECLARE @SQL NVARCHAR(MAX);

    SELECT @MaxReportConfigId = ISNULL(MAX(row_id), 0)
    FROM dbo.s_report_config;

    SET @SQL = 'ALTER SEQUENCE seq_report_config RESTART WITH '
             + CAST(@MaxReportConfigId + 1 AS VARCHAR(20));

    EXEC(@SQL);
END
GO

-------------------------------------------------------
-- s_logical_sql_config
-------------------------------------------------------
EXEC rwf_sp_create_seq_for_table
    @sTableName = 's_logical_sql_config',
    @sSeqName = 'seq_logical_sql_config';

IF EXISTS (SELECT 1 FROM dbo.s_logical_sql_config)
BEGIN
    DECLARE @MaxLogicalSqlId BIGINT;
    DECLARE @SQL NVARCHAR(MAX);

    SELECT @MaxLogicalSqlId = ISNULL(MAX(row_id), 0)
    FROM dbo.s_logical_sql_config;

    SET @SQL = 'ALTER SEQUENCE seq_logical_sql_config RESTART WITH '
             + CAST(@MaxLogicalSqlId + 1 AS VARCHAR(20));

    EXEC(@SQL);
END
GO

-------------------------------------------------------
-- s_report_column_config
-------------------------------------------------------
EXEC rwf_sp_create_seq_for_table
    @sTableName = 's_report_column_config',
    @sSeqName = 'seq_report_column_config';

IF EXISTS (SELECT 1 FROM dbo.s_report_column_config)
BEGIN
    DECLARE @MaxReportColumnId BIGINT;
    DECLARE @SQL NVARCHAR(MAX);

    SELECT @MaxReportColumnId = ISNULL(MAX(row_id), 0)
    FROM dbo.s_report_column_config;

    SET @SQL = 'ALTER SEQUENCE seq_report_column_config RESTART WITH '
             + CAST(@MaxReportColumnId + 1 AS VARCHAR(20));

    EXEC(@SQL);
END
GO