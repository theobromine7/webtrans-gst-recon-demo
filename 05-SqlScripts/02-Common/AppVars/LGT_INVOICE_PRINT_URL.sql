begin try
	declare @nDataTypeRowId int = (select row_id from tbl_app_list_elm where elm_ref = 'STRING');
	declare @nSysDefRowId int = (select row_id from tbl_app_list_elm where elm_ref = 'SYSTEM_DEFINED');
	declare @nGlobalRowId int = (select row_id from tbl_app_list_elm where elm_ref = 'GLOBAL');
	declare @sNewAppVarName varchar(80) = 'LGT_INVOICE_PRINT_URL';

   declare @nNewRowId int = 0;
   declare @oTable table (NewRowId int); 
   --declare @sAppVarValue varchar(150) = 'http://178.63.40.241:6020/Reports/PrintView.aspx?report={1}&param=ChallenNo-{0}';
   declare @sAppVarValue varchar(150) = 'http://www.rightwayserp.in/Reports/PrintView.aspx?report={1}&param=ChallenNo-{0}';
  --
   begin transaction;
   
	if not exists (select 1 from tbl_app_config_var where var_name = @sNewAppVarName) begin
		insert @oTable(NewRowId) exec dbo.jwf_sp_getNewRowId @sObject = 'app_config_var';
		select @nNewRowId = NewRowId + 1 from @oTable;

		print @sNewAppVarName + ',' + cast(@nNewRowId as varchar);

		insert into tbl_app_config_var 
			(row_id, var_name, datatype, scope, var_type, def_value, datatypes2app_elm, scope2app_elm, var_type2app_elm, remark, createdate, updatedate, used_in_pgname) 
		values
			(@nNewRowId, @sNewAppVarName, 0, 0, 0, @sAppVarValue, @nDataTypeRowId, @nSysDefRowId, @nGlobalRowId, 'Print URL for GDM with get parameters', sysdatetime(), sysdatetime(), 'JWF LR Page')

	end
	else begin
			update tbl_app_config_var set def_value=@sAppVarValue where var_name = @sNewAppVarName
	end ;	
	
   commit transaction;
end try
begin catch
   rollback transaction;
   throw;
end catch;   

go


