IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_TRANSFER_DETAILS'
)
BEGIN

CREATE TABLE [dbo].[TBL_TRANSFER_DETAILS](
	[row_id] [int] NOT NULL,
	[foc_obj_id] [int] NULL,
	[foc_row_id] [int] NULL,
	[transdet2transfer_head] [int] NULL,
	[transdet2lr_head] [int] NULL,
 CONSTRAINT [PK_tbl_transfer_details] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
End
GO


