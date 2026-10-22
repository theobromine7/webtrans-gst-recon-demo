

exec rwf_sp_create_seq_for_table @sTableName='tbl_user', @sSeqName='seq_user';

exec rwf_sp_create_seq_for_table @sTableName='TBL_USER_ROLE_MAPPING', @sSeqName='seq_USER_ROLE_MAPPING';

exec rwf_sp_create_seq_for_table @sTableName='tbl_user_location', @sSeqName='seq_user_location';

exec rwf_sp_create_seq_for_table @sTableName='tbl_user_branch', @sSeqName='seq_user_branch';

exec rwf_sp_create_seq_for_table @sTableName='tbl_user_dept', @sSeqName='seq_user_dept';
