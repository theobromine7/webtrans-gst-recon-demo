/*
    Webtrans migration: Bill Tracking configurable SQL SPs
    Version : Initial
    Date    : 05-Jun-2026
*/

DECLARE @sLogicalSqlId VARCHAR(200) = 'rpt_tracking_firstmile_details';

IF NOT EXISTS
(
    SELECT 1
    FROM s_logical_sql_config
    WHERE sql_logical_id = @sLogicalSqlId
    AND version = 0
)
BEGIN

    INSERT INTO s_logical_sql_config
    (
	    row_id,
        sql_logical_id,
        version,
        active,
        version_comments,
        sql_actual_name,
        sql_type,
        sql_query,
        create_date,
        modify_date
    )
    VALUES
    (
		NEXT VALUE FOR seq_logical_sql_config,
        @sLogicalSqlId,
        0,
        1,
        'standard version not for specific client',
        'lgt_sp_tracking_firstmile',
        0,
        NULL,
        GETDATE(),
        GETDATE()
    );

    PRINT CONCAT(@sLogicalSqlId,' version "0" configuration data is inserted');

END
ELSE
BEGIN

    PRINT CONCAT(@sLogicalSqlId,' version "0" already exists');
END;

GO