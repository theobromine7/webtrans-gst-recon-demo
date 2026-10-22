

IF OBJECT_ID('dbo.rwf_sp_create_seq_for_table', 'P') IS NOT NULL
BEGIN
    EXEC rwf_sp_create_seq_for_table 'tbl_JobCard_head',        'seq_JobCard_head';
    EXEC rwf_sp_create_seq_for_table 'tbl_JobCard_details',    'seq_JobCard_details';
   
END;