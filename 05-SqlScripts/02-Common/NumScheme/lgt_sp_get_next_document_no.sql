/* 
	Date			: 29-04-2026, 04-05-2026
	SP Name		: lgt_sp_get_next_document_no
	Description	: Use generate new doc No for all webtrans documents (commit or not parm not added)
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_get_next_document_no' and type = 'P')
begin
   drop procedure lgt_sp_get_next_document_no;
end

go

/*  account (new field), state (), branch, customer - linked master type */
create procedure lgt_sp_get_next_document_no(
	@sDocType varchar(50),
	@nLinkedRowId int,
	@sFinancialYear varchar(4),
	@sNewDocNo varchar(30) output
)	
as
begin
	declare @nDocHeadRowId int = -1;		
	declare @nLinkedEntityType int = 0, @nCounterPadSize int = 0, @sPrefix varchar(6) = '', @sDataEntityId varchar(30) = ''; 
	declare @sDocTmpl varchar(200) = '', @sPadZeros varchar(10) = '', @nNewCounter int = -1, @sNewCounter varchar(20) = '';
	declare @nSrcTblId int = 0, @nDesTblId int = 0;

	select 
		@nDocHeadRowId = row_id, @nLinkedEntityType = linked_entity_type, @nCounterPadSize = pad_size, 
		@sPrefix = prefix, @sDocTmpl = doc_template, @nSrcTblId = src_tbl_id, @nDesTblId = des_tbl_id
	from s_num_scheme_head
	where doc_type = @sDocType;

	select @sDataEntityId = case
		when (@nLinkedEntityType = 3) then isnull((select branch_id from tbl_branch where row_id = @nLinkedRowId), 'ERROR!')
		when (@nLinkedEntityType = 2) then isnull((select state_alfa_code from tbl_state where row_id = @nLinkedRowId), 'ERROR!')		
		else 'ERROR!'
	end;	
	
	set @sPadZeros = replicate('0',@nCounterPadSize);	

	/* Step 1 = normal flow */	
	select @nNewCounter = counter
	from s_num_scheme_counter with (updlock, index(unique_num_scheme_counter), rowlock)
	where num_scheme_head2counter = @nDocHeadRowId
	and   linked_row_id = @nLinkedRowId;

	/* Step 2 = this will execute only once for each branch */	
	if (@nNewCounter < 0) begin
		exec lgt_sp_get_current_legacy_counter @sDocType = @sDocType, 
			@nLinkedEntityType = @nLinkedEntityType, @nLinkedRowId = @nLinkedRowId,
			@nSrcTblId = @nSrcTblId,	@nDesTblId = @nDesTblId,
			@nDocCounter = @nNewCounter output;

		insert into s_num_scheme_counter 
			(num_scheme_head2counter, linked_row_id, counter, create_date, last_consumed_date)
		values
			(@nDocHeadRowId, @nLinkedRowId, @nNewCounter, getdate(), getdate());
	end;
	
	/* Step 3 = normal flow */
	update s_num_scheme_counter 
	set counter = counter + 1,  last_consumed_date = getdate() 
	where num_scheme_head2counter = @nDocHeadRowId
	and   linked_row_id = @nLinkedRowId;

	set @sNewCounter = format(@nNewCounter, @sPadZeros);		
	set @sNewDocNo = replace(replace(replace(replace(@sDocTmpl,'{fy}',@sFinancialYear), '{branchid}',@sDataEntityId),'{counter}',@sNewCounter),'{stateid}',@sDataEntityId);
end;

go

/*
	declare @sGeneratedDocNo varchar(30) = '';
	exec lgt_sp_get_next_document_no 
		@sDocType = 'poc',
		@nLinkedRowId = 555, @sFinancialYear = '26',
		@sNewDocNo = @sGeneratedDocNo output

	select @sGeneratedDocNo as NewDocNo;
	select * from s_num_scheme_counter where linked_row_id = 555 and num_scheme_head2counter = (select row_id from s_num_scheme_head where doc_type = 'poc');

	go
*/

