
IF OBJECT_ID('dbo.rwf_sp_create_seq_for_table', 'P') IS NOT NULL
BEGIN
    exec rwf_sp_create_seq_for_table @sTableName='tbl_requisition_head', @sSeqName='seq_tbl_requisition_head';
    exec rwf_sp_create_seq_for_table @sTableName='tbl_requisition_details', @sSeqName='seq_tbl_requisition_details';
   
END;
 
	
