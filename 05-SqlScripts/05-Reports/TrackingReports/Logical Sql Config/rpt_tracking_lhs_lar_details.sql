/*
    Webtrans migration: Bill Tracking configurable SQL SPs
    Version : 0 and 1
    Date    : 05-Jun-2026
*/


DECLARE @sLogicalSqlId VARCHAR(200) = 'rpt_tracking_lhs_lar_details';

DECLARE @nSqlConfigRowId INT = 0;

DECLARE @ActiveVersion INT = 0;



UPDATE s_logical_sql_config
SET 
active = 0,
modify_date = GETDATE()
WHERE sql_logical_id = @sLogicalSqlId;



/*====================================================
 VERSION 0 - STANDARD
====================================================*/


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
    CASE WHEN @ActiveVersion = 0 THEN 1 ELSE 0 END,
    'standard version not for specific client',
    'lgt_sp_Lhs_Tracking',
    0,
    NULL,
    GETDATE(),
    GETDATE()
)


PRINT 'Version 0 SQL configuration inserted';


END


ELSE

BEGIN


SET @nSqlConfigRowId =
(
SELECT row_id
FROM s_logical_sql_config
WHERE sql_logical_id=@sLogicalSqlId
AND version=0
)


UPDATE s_logical_sql_config
SET
sql_actual_name='lgt_sp_Lhs_Tracking',
sql_type=0,
sql_query=NULL,
active = CASE WHEN @ActiveVersion = 0 THEN 1 ELSE 0 END,
modify_date=GETDATE(),
version_comments=
CONCAT(ISNULL(version_comments,''),' updated')
WHERE row_id=@nSqlConfigRowId


PRINT 'Version 0 SQL configuration updated';


END





/*====================================================
 VERSION 1 -  CLIENT SPECIFIC  - FTL 
====================================================*/


IF NOT EXISTS
(
    SELECT 1
    FROM s_logical_sql_config
    WHERE sql_logical_id=@sLogicalSqlId
    AND version=1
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
    CASE WHEN @ActiveVersion = 1 THEN 1 ELSE 0 END,
    'client specific version FTL',
    'lgt_sp_Lhs_Tracking1',
    0,
    NULL,
    GETDATE(),
    GETDATE()
)


PRINT 'Version 1 SQL configuration inserted';


END


ELSE

BEGIN


SET @nSqlConfigRowId =
(
SELECT row_id
FROM s_logical_sql_config
WHERE sql_logical_id=@sLogicalSqlId
AND version=1
)



UPDATE s_logical_sql_config
SET

sql_actual_name='lgt_sp_Lhs_Tracking1',
sql_type=0,
sql_query=NULL,
active = CASE WHEN @ActiveVersion = 1 THEN 1 ELSE 0 END,
modify_date=GETDATE(),
version_comments=
CONCAT(ISNULL(version_comments,''),' updated')

WHERE row_id=@nSqlConfigRowId



PRINT 'Version 1 SQL configuration updated';


END



GO