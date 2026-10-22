

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[TBL_INDENT_HEAD_EXT](
	[Indent_row_id] [int] NOT NULL,
	[Indent_id] [varchar](100) NOT NULL,
	[Lr_row_id] [int] NOT NULL,
	[lr_id] [varchar](100) NULL,
	[lhs_row_id_first] [int] NULL,
	[lhs_no_first] [varchar](20) NULL,
	[lar_row_id_last] [int] NULL,
	[lar_no_last] [varchar](20) NULL,
	[lar_UnloadDtAtDest] [datetime] NULL,
	[lhs_dt_arrived_at_origin] [datetime] NULL,
 CONSTRAINT [PK_TBL_INDENT_HEAD_EXT] PRIMARY KEY CLUSTERED 
(
	[Indent_row_id] ASC,
	[Lr_row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


