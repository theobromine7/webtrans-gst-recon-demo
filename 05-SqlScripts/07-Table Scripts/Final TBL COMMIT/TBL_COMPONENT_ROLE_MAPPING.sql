 
CREATE TABLE [dbo].[TBL_COMPONENT_ROLE_MAPPING](
	[row_id] [int] NOT NULL,
	[comp_rol_map2user_role] [int] NULL,
	[comp_rol_map2component_master] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

alter table s_legacy_session_data
alter column legacy_session_data
varchar(max)


