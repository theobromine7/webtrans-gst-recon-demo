
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_DS_HEAD'
      AND schema_id = ('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_DS_HEAD](
	[row_id] [int] NOT NULL,
	[ds_date] [datetime2](7) NULL,
	[ds_ref] [varchar](500) NULL,
	[ds_id] [varchar](100) NULL,
	[ds_head2branch] [int] NULL,
	[ds_head2bus_acc] [int] NULL,
	[ds_head2bus_dept] [int] NULL,
	[ds_entry_type2app_elm] [int] NULL,
	[ds_head2challan_head] [int] NULL,
	[_f_row_id] [int] NULL,
	[_f_obj_id] [int] NULL,
 CONSTRAINT [PK_tbl_ds_head] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]

END
GO


