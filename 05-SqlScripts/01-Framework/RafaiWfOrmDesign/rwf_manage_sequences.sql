exec rwf_sp_create_seq_for_table @sTableName='tbl_gdm_head', @sSeqName='seq_gdm_head';
exec rwf_sp_create_seq_for_table @sTableName='tbl_gdm_details', @sSeqName='seq_gdm_details';

exec rwf_sp_create_seq_for_table @sTableName='tbl_lhs_head', @sSeqName='seq_lhs_head';
exec rwf_sp_create_seq_for_table @sTableName='tbl_lhs_det', @sSeqName='seq_lhs_det';
exec rwf_sp_create_seq_for_table @sTableName='tbl_lhs_charges', @sSeqName='seq_lhs_charges';
exec rwf_sp_create_seq_for_table @sTableName='tbl_lhs_route_seq', @sSeqName='seq_lhs_route_seq';
exec rwf_sp_create_seq_for_table @sTableName='tbl_lhs_advance', @sSeqName='seq_lhs_advance';
exec rwf_sp_create_seq_for_table @sTableName='tbl_ds_head', @sSeqName='seq_ds_head';
exec rwf_sp_create_seq_for_table @sTableName='tbl_pod_details', @sSeqName='seq_pod_details';

exec rwf_sp_create_seq_for_table @sTableName='tbl_fleet_diesel_entry', @sSeqName='seq_fleet_diesel_entry';

/*
	declare @nNewRowId int = 0;
	exec rwf_sp_getNewRowId @sSeqObjectName='seq_gdm_head', @nNewRowId = @nNewRowId output;
	select @nNewRowId;	
*/




