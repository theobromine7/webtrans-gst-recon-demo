
IF NOT EXISTS (
    SELECT 1
    FROM sys.tables t
    INNER JOIN sys.schemas s 
        ON t.schema_id = s.schema_id
    WHERE t.name = 'TBL_LOADINGSHEET_HEAD'
      AND s.name = 'dbo'
)
BEGIN
CREATE TABLE [dbo].[TBL_LOADINGSHEET_HEAD](
	[row_id] [int] NOT NULL,
	[ls_no] [varchar](max) NULL,
	[ls_create_dt_time] [datetime2](7) NULL,
	[ls_remarks] [varchar](125) NULL,
	[ls_loader2contact] [int] NULL,
	[ls_tobranch2branch] [int] NULL,
	[ls_vehicleno2vehicle] [int] NULL,
	[ls_frmbr2branch] [int] NULL,
	[is_gdm_create] [int] NULL,
	[is_exclude] [int] NULL,
	[ls_executive2contact] [int] NULL,
 CONSTRAINT [PK_tbl_loadingsheet_head] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
end
GO


