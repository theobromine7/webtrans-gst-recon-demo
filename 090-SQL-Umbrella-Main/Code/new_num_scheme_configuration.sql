/*
	Webtrans migration: All new refined num scheme tables for document id generations. For avoiding locking conflicts
	Version: Initial tables
	Date: 02-Nov-2023, 05-04-2024		
*/

declare @sDocType varchar(50) = '';

/* poc for unit testing */
set @sDocType = 'POC';
if not exists(select 1 from s_num_scheme_head where doc_type = @sDocType) begin
	insert into s_num_scheme_head
	(doc_type, linked_entity_type, total_length, pad_size, prefix, doc_template, consuming_table_column, create_date, modify_date)
	values
	(@sDocType, 3, 15, 6, 'LS', '{fy}{branchid}{counter}', 'tbl_poc_head.doc_id', getdate(), getdate());
	
	print concat('new doc type scheme data for `',@sDocType,'` inserted');  
end else 
	print concat('new doc type scheme data for `',@sDocType,'` already exists');  

/* CS = tbl_challen_head_sales.challen_id */
set @sDocType = 'CS';
if not exists(select 1 from s_num_scheme_head where doc_type = @sDocType) begin
	insert into s_num_scheme_head
	(doc_type, linked_entity_type, total_length, pad_size, prefix, doc_template, consuming_table_column, create_date, modify_date)
	values
	(@sDocType, 3, 15, 6, '', '{fy}{branchid}{counter}', 'tbl_challen_head_sales.challen_id', getdate(), getdate());

	print concat('new doc type scheme data for `',@sDocType,'` inserted');  
end else 
	print concat('new doc type scheme data for `',@sDocType,'` already exists');  

/*
	drop table s_num_scheme_head;
	drop table s_num_scheme_counter;   	
	truncate table s_num_scheme_counter;
	
	select * from s_num_scheme_head;
	select * from s_num_scheme_counter;
*/
