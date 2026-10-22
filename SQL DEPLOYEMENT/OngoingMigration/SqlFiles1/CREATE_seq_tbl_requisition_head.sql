
IF OBJECT_ID('dbo.rwf_sp_create_seq_for_table', 'P') IS NOT NULL
BEGIN
   
    EXEC rwf_sp_create_seq_for_table 'tbl_requisition_head',   'seq_tbl_requisition_head';
    EXEC rwf_sp_create_seq_for_table 'tbl_requisition_details','seq_tbl_requisition_details';
END;