/*
	Webtrans migration: New refined num scheme tables data or configuration script for document id generations
	Version: Initial
	Date: 19-May-2026
*/

declare @sDocType varchar(50) = '';

/* poc for unit testing */
set @sDocType = 'POC';
if not exists(select 1 from s_num_scheme_head where doc_type = @sDocType) begin
	insert into s_num_scheme_head
	(doc_type, linked_entity_type, total_length, pad_size, prefix, doc_template, src_tbl_id, des_tbl_id, consuming_table_column, create_date, modify_date)
	values
	(@sDocType, 3, 15, 6, 'LS', '{fy}{branchid}{counter}', -1, -1, 'tbl_poc_head.doc_id', getdate(), getdate());
	
	print concat('new doc type scheme data for `',@sDocType,'` inserted');  
end else 
	print concat('new doc type scheme data for `',@sDocType,'` already exists');  

/* CS = tbl_challen_head_sales.challen_id */
set @sDocType = 'CS';
if not exists(select 1 from s_num_scheme_head where doc_type = @sDocType) begin
	insert into s_num_scheme_head
	(doc_type, linked_entity_type, total_length, pad_size, prefix, doc_template, src_tbl_id, des_tbl_id, consuming_table_column, create_date, modify_date)
	values
	(@sDocType, 3, 10, 8, '', '{branchid}{counter}', 1001, 12, 'tbl_challen_head_sales.challen_id', getdate(), getdate());

	print concat('new doc type scheme data for `',@sDocType,'` inserted');  
end else 
	print concat('new doc type scheme data for `',@sDocType,'` already exists');  

/*	
	select * from s_num_scheme_head;
	select * from s_num_scheme_counter;
*/
