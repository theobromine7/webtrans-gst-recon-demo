IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'tbl_vehicle_tat'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
create table tbl_vehicle_tat
(
row_id int Not Null,
from_branch2branch int,
to_branch2branch int,
from_city2city int,
to_city2city int,
from_km float,
to_km float,
customer2bus_cust int,
vehicle_type2vehicle_type int,
tatdays_internal int,
tatdays_customer int,
DktFlag int
)
END
Else
Begin
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_vehicle_tat','from_branch2branch','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_vehicle_tat','to_branch2branch','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_vehicle_tat','from_city2city','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_vehicle_tat','to_city2city','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_vehicle_tat','from_km','float',1;
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_vehicle_tat','to_km','float',1;
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_vehicle_tat','customer2bus_cust','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_vehicle_tat','vehicle_type2vehicle_type','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_vehicle_tat','tatdays_internal','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_vehicle_tat','tatdays_customer','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_vehicle_tat','DktFlag','INT',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_vehicle_tat'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_vehicle_tat', 
        @sSeqName   = 'seq_vehicle_tat';

    GRANT UPDATE ON OBJECT::seq_vehicle_tat TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_vehicle_tat')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_vehicle_tat
    ADD CONSTRAINT DF_tbl_vehicle_tat_ROWID
    DEFAULT (NEXT VALUE FOR seq_vehicle_tat) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_vehicle_tat)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_vehicle_tat;

    SET @sql = 'ALTER SEQUENCE seq_vehicle_tat RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO