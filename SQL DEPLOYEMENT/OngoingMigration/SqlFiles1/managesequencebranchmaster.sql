exec rwf_sp_create_seq_for_table @sTableName='TBL_BRANCH', @sSeqName='seq_branch';
exec rwf_sp_create_seq_for_table @sTableName='TBL_ADDRESS', @sSeqName='seq_ADDRESS';
exec rwf_sp_create_seq_for_table @sTableName='tbl_branch_dept', @sSeqName='seq_branch_dept';

exec rwf_sp_create_seq_for_table @sTableName='tbl_Branch_Delivery_Agent', @sSeqName='seq_Branch_Delivery_Agent';
exec rwf_sp_create_seq_for_table @sTableName='tbl_Branch_Booking_Agent', @sSeqName='seq_Branch_Booking_Agent';
exec rwf_sp_create_seq_for_table @sTableName='tbl_Branch_Area_Mapping', @sSeqName='seq_Branch_Area_Mapping';
exec rwf_sp_create_seq_for_table @sTableName='tbl_branch_target', @sSeqName='seq_branch_target';


CREATE TABLE [dbo].[tbl_branch_dept](
	[row_id] [int] NULL,
	[branch2branch] [int] NULL,
	[dept2bus_dept] [int] NULL
) ON [PRIMARY]
GO