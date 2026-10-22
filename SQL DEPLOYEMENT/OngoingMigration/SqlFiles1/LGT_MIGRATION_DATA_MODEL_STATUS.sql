begin try
	declare @nDataTypeRowId int = (select row_id from tbl_app_list_elm where elm_ref = 'STRING');
	declare @nSysDefRowId int = (select row_id from tbl_app_list_elm where elm_ref = 'SYSTEM_DEFINED');
	declare @nGlobalRowId int = (select row_id from tbl_app_list_elm where elm_ref = 'GLOBAL');
	declare @sNewAppVarName varchar(80) = 'LGT_MIGRATION_DATA_MODEL_STATUS';
	declare @sNewAppVarValue varchar(max) = '{ "UserAssignedBranches": "0", "Other": "0" }';

   declare @nNewRowId int = 0;
   declare @oTable table (NewRowId int);   
  
   begin transaction;
   
	if not exists (select 1 from tbl_app_config_var where var_name = @sNewAppVarName) begin
		insert @oTable(NewRowId) exec dbo.jwf_sp_getNewRowId @sObject = 'app_config_var';
		select @nNewRowId = NewRowId + 1 from @oTable;

		print @sNewAppVarName + ',' + cast(@nNewRowId as varchar);

		insert into tbl_app_config_var 
			(row_id, var_name, datatype, scope, var_type, def_value, datatypes2app_elm, scope2app_elm, var_type2app_elm, remark, createdate, updatedate, used_in_pgname) 
		values
			(@nNewRowId, @sNewAppVarName, 0, 0, 0, @sNewAppVarValue, @nDataTypeRowId, @nSysDefRowId, @nGlobalRowId, 'Migration data model status for customer', sysdatetime(), sysdatetime(), 'LGT Migrated Code')
	end;	
	
   commit transaction;
end try
begin catch
   rollback transaction;
   throw;
end catch;   

go


