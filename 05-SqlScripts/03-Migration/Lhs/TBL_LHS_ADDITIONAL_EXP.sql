
IF OBJECT_ID('dbo.TBL_LHS_ADDITIONAL_EXP', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[TBL_LHS_ADDITIONAL_EXP](
	[row_id] [int] NOT NULL,
	[lhs_addexp2lhs_head] [int] NULL,
	linked_dt datetime2 NULL,
	[perticulars] [varchar](max) NULL,
	[remark] [varchar](max) NULL,
	[currency2currency] [int] NULL,
	[exp2chrghead] [int] NULL,
	[amount] [float] NULL,

 CONSTRAINT [PK_tbl_lhs_additional_exp] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
print 'Table TBL_LHS_ADDITIONAL_EXP Added '

end 
else
begin
print 'Table TBL_LHS_ADDITIONAL_EXP Alredy Exist'
end
GO
