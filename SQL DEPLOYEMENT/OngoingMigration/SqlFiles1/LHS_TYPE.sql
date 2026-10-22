begin try
	declare @sNewDropdownName varchar(80) = 'Lhs Type', @sNewDropdownRef varchar(80) = 'LHS_TYPE';
   declare @nNewRowId int = 0, @nNewListRowId int = 0;
   declare @oTable table (NewRowId int);   

	/*
	if exists (select 1 from tbl_rowids where tbl_id = 33 and offset between 670 and 680) begin
		begin transaction;
		
		update tbl_rowids 
		set offset = offset + 100
		where tbl_id = 33;
		
		commit transaction;
	end;
	*/
	
   begin transaction;
   
	if not exists (select 1 from tbl_app_list where list_ref = @sNewDropdownRef) begin
		insert @oTable(NewRowId) exec dbo.jwf_sp_getNewRowId @sObject = 'app_list';
		select @nNewListRowId = NewRowId + 1 from @oTable;

		print 'New List Row id ' + @sNewDropdownRef + ' , ' + cast(@nNewListRowId as varchar);

		insert into tbl_app_list 
			(row_id,name,list_ref,createdate,updatedate) 
		values
			(@nNewListRowId,@sNewDropdownName, @sNewDropdownRef, sysdatetime(), sysdatetime());		

		delete from @oTable;
		insert @oTable(NewRowId) exec dbo.jwf_sp_getNewRowId @sObject = 'app_list_elm';
		select @nNewRowId = NewRowId + 1 from @oTable;
		
		insert into tbl_app_list_elm 
			(row_id,name,pos,elm_ref,is_default,active,list_elm2app_list,createdate,updatedate) 
		values
			(@nNewRowId,'Regular', 1, 'REGULAR_LHS', 1, 1, @nNewListRowId, sysdatetime(), sysdatetime());
			
		delete from @oTable;
		insert @oTable(NewRowId) exec dbo.jwf_sp_getNewRowId @sObject = 'app_list_elm';
		select @nNewRowId = NewRowId + 1 from @oTable;
		
		insert into tbl_app_list_elm 
			(row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate) 
		values
			(@nNewRowId,'Fleet', 2, 'FLEET_LHS', 0, 1, @nNewListRowId, sysdatetime(), sysdatetime());		

		delete from @oTable;
		insert @oTable(NewRowId) exec dbo.jwf_sp_getNewRowId @sObject = 'app_list_elm';
		select @nNewRowId = NewRowId + 1 from @oTable;
		
		insert into tbl_app_list_elm 
			(row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate) 
		values
			(@nNewRowId,'FTL', 3, 'FTL_LHS', 0, 1, @nNewListRowId, sysdatetime(), sysdatetime());		
	end else 
		print concat('App drop down list ''', @sNewDropdownRef, ''' already exists');
	
   commit transaction;
end try
begin catch
   rollback transaction;
   throw;
end catch;   

go


