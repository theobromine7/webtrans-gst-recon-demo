

 exec rwf_sp_create_seq_for_table @sTableName='tbl_JobCard_head', @sSeqName='seq_JobCard_head';
    exec rwf_sp_create_seq_for_table @sTableName='tbl_JobCard_details', @sSeqName='JobCard_details';
	 exec rwf_sp_create_seq_for_table @sTableName='tbl_requisition_head', @sSeqName='seq_tbl_requisition_head';
    exec rwf_sp_create_seq_for_table @sTableName='tbl_requisition_details', @sSeqName='seq_tbl_requisition_details';
