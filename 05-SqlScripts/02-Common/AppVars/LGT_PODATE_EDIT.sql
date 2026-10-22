if not exists (
	select 1
	from TBL_APP_CONFIG_VAR
	where
	   lower(var_name) = lower('LGT_PODATE_EDIT')
	
)
begin
	INSERT INTO [dbo].[TBL_APP_CONFIG_VAR] ([row_id],[var_name],[datatype],[scope],[var_type],[def_value],[datatypes2app_elm],[scope2app_elm],[var_type2app_elm],[remark],[createdate])
     VALUES (805306608,'LGT_PODATE_EDIT',0,0,0,1,268435604,268435612,268435610,'PO GRN DATE EDIT',GETDATE())
	print 'new appvariable `LGT_PODATE_EDIT` added in table TBL_APP_CONFIG_VAR';
end else
	print 'new appvariable `LGT_PODATE_EDIT` already exists in table TBL_APP_CONFIG_VAR';

go




