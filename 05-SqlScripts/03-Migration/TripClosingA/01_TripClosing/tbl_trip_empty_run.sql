

IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_trip_empty_run' 
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[tbl_trip_empty_run](
	[row_id] [int] NOT NULL,
	[trip2trip] [int] NULL,
	[km] [float] NULL,
	[remarks] [nvarchar](255) NULL,
	[fromarea2_area] [int] NULL,
	[toarea2_area] [int] NULL,
	[isFinal] [bit] NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
 
  
	EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_trip_empty_run',
        @sSeqName = 'seq_trip_empty_run';

    GRANT UPDATE ON OBJECT::seq_COMPONENT_MASTER TO PUBLIC;
   
    ALTER TABLE [dbo].[tbl_trip_empty_run] 
    ADD CONSTRAINT DF_tbl_trip_empty_run_ROWID  
    DEFAULT (NEXT VALUE FOR seq_trip_empty_run) FOR row_id;
END
GO



