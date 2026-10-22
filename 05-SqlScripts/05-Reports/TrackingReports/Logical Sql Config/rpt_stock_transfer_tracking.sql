/*
Webtrans migration: Bill Tracking configurable SQL SPs
Version : 0 and 1
Date    : 05-Jun-2026
*/

DECLARE @sLogicalSqlId VARCHAR(200) = 'rpt_stock_transfer_tracking';
DECLARE @ActiveVersion INT = 0;

/* Disable other versions */
UPDATE s_logical_sql_config
SET
    active = 0,
    modify_date = GETDATE()
WHERE sql_logical_id = @sLogicalSqlId
  AND version <> @ActiveVersion;


/*====================================================*
 * VERSION 0
 *====================================================*/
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
        CASE
            WHEN @ActiveVersion = 0 THEN 1
            ELSE 0
        END,
        'standard version not for specific client',
        'lgt_sp_tracking',
        0,
        NULL,
        GETDATE(),
        GETDATE()
    );

    PRINT 'Version 0 inserted';

END
ELSE
BEGIN

    UPDATE s_logical_sql_config
    SET
        active =
            CASE
                WHEN @ActiveVersion = 0 THEN 1
                ELSE 0
            END,
        modify_date = GETDATE(),
        version_comments =
            CONCAT(
                ISNULL(version_comments, ''),
                ' updated'
            )
    WHERE sql_logical_id = @sLogicalSqlId
      AND version = 0;

    PRINT 'Version 0 updated';

END;


/*====================================================*
 * VERSION 1
 *====================================================*/
IF NOT EXISTS
(
    SELECT 1
    FROM s_logical_sql_config
    WHERE sql_logical_id = @sLogicalSqlId
      AND version = 1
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
        1,
        CASE
            WHEN @ActiveVersion = 1 THEN 1
            ELSE 0
        END,
        'client specific version 1 FTL',
        'lgt_sp_tracking1',
        0,
        NULL,
        GETDATE(),
        GETDATE()
    );

    PRINT 'Version 1 inserted';

END
ELSE
BEGIN

    UPDATE s_logical_sql_config
    SET
        active =
            CASE
                WHEN @ActiveVersion = 1 THEN 1
                ELSE 0
            END,
        modify_date = GETDATE(),
        version_comments =
            CONCAT(
                ISNULL(version_comments, ''),
                ' updated'
            )
    WHERE sql_logical_id = @sLogicalSqlId
      AND version = 1;

    PRINT 'Version 1 updated';

END;

GO