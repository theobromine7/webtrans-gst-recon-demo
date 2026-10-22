IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'tbl_docket_tat'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
create table tbl_docket_tat
(
row_id int Not Null,
from_branch2branch int Null,
to_branch2branch int Null,
from_city2city int Null,
to_city2city int Null,
from_km float Null,
to_km float Null,
customer2bus_cust int Null,
tatdays_internal int Null,
tatdays_customer int Null,
cutoff_time time Null,
DktFlag int Null,
createdDate datetime Null
);
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'tbl_docket_tat','from_branch2branch','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_docket_tat','to_branch2branch','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_docket_tat','from_city2city','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_docket_tat','to_city2city','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_docket_tat','from_km','float',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_docket_tat','to_km','float',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_docket_tat','customer2bus_cust','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_docket_tat','tatdays_internal','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_docket_tat','tatdays_customer','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_docket_tat','cutoff_time','time',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_docket_tat','DktFlag','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_docket_tat','createdDate','datetime',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_docket_tat'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_docket_tat', 
        @sSeqName   = 'seq_docket_tat';

    GRANT UPDATE ON OBJECT::seq_docket_tat TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('tbl_docket_tat')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE tbl_docket_tat
    ADD CONSTRAINT DF_tbl_docket_tat_ROWID
    DEFAULT (NEXT VALUE FOR seq_docket_tat) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM tbl_docket_tat)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM tbl_docket_tat;

    SET @sql = 'ALTER SEQUENCE seq_docket_tat RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO



 