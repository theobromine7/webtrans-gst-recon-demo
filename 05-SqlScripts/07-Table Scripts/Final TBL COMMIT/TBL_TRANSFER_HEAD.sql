IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_TRANSFER_HEAD'
)
BEGIN
CREATE TABLE [dbo].[TBL_TRANSFER_HEAD](
	[row_id] [int] NOT NULL,
    transferno VARCHAR(50),
    transdate DATETIME2,
    reason VARCHAR(200),
    vehicleno VARCHAR(20),
    remark VARCHAR(200),
    parkdatetime DATETIME2,
    trans_from_1br2branch INT,
    trans_to_br2branch INT,
    trans_loader2contact INT,
    trans_vendors2bus_cust INT,
    resp_from_person2contact INT,
    resp_to_person2contact INT,
    trans_created2bus_acc INT,
    trans_created2bus_dept INT,
    trans_vehicle2vehicle INT,
    trans_vehicletype2vehicle_type INT,
    trans_veh_own2app_elm INT,
    trans_create2user INT,
    trans_gdn2branch INT,
    ConsolidateEwayBills VARCHAR(500),
    isFinal BIT,
    receive_date DATETIME2,
    isReceived BIT,
	ischngallrtobr BIT,
 CONSTRAINT [PK_tbl_transfer_head] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
)
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','row_id','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','transferno','VARCHAR(50)',50;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','transdate','DATETIME2',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','reason','VARCHAR(200)',200;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','vehicleno','VARCHAR(20)',20;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','remark','VARCHAR(200)',200;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','parkdatetime','DATETIME2',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','trans_from_1br2branch','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','trans_to_br2branch','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','trans_loader2contact','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','trans_vendors2bus_cust','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','resp_from_person2contact','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','resp_to_person2contact','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','trans_created2bus_acc','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','trans_created2bus_dept','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','trans_vehicle2vehicle','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','trans_vehicletype2vehicle_type','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','trans_veh_own2app_elm','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','trans_create2user','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','trans_gdn2branch','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','ConsolidateEwayBills','VARCHAR(500)',500;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','isFinal','BIT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','receive_date','DATETIME2',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','isReceived','BIT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','ischngallrtobr','BIT',0;

End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_TRANSFER_HEAD'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_TRANSFER_HEAD', 
        @sSeqName   = 'seq_TRANSFER_HEAD';

    GRANT UPDATE ON OBJECT::seq_TRANSFER_HEAD TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_TRANSFER_HEAD')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_TRANSFER_HEAD
    ADD CONSTRAINT DF_TBL_TRANSFER_HEAD_ROWID
    DEFAULT (NEXT VALUE FOR seq_TRANSFER_HEAD) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_TRANSFER_HEAD)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_TRANSFER_HEAD;

    SET @sql = 'ALTER SEQUENCE seq_TRANSFER_HEAD RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO