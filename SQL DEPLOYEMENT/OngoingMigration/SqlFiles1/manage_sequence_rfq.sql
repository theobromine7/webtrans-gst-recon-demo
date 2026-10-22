

exec rwf_sp_create_seq_for_table @sTableName='TBL_RFQ_HEAD', @sSeqName='seq_rfq_head';
exec rwf_sp_create_seq_for_table @sTableName='TBL_RFQ_ENTRY', @sSeqName='seq_rfq_entry';
exec rwf_sp_create_seq_for_table @sTableName='TBL_RFQ_CHARGES', @sSeqName='seq_rfq_charges';

