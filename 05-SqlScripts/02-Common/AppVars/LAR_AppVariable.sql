/* new field (1) in TBL_APP_CONFIG_VAR  */
if not exists (
	select 1
	from TBL_APP_CONFIG_VAR
	where
	   lower(var_name) = lower('LarImageUpload')
	
)
begin
	INSERT INTO [dbo].[TBL_APP_CONFIG_VAR] ([row_id],[var_name],[datatype],[scope],[var_type],[def_value],[datatypes2app_elm],[scope2app_elm],[var_type2app_elm],[remark],[createdate])
     VALUES (805306599,'LarImageUpload',0,0,0,0,268435604,268435612,268435610,'LAR Image upload',GETDATE())
	print 'new appvariable `LarImageUpload` added in table TBL_APP_CONFIG_VAR';
end else
	print 'new appvariable `LarImageUpload` already exists in table TBL_APP_CONFIG_VAR';

go

/* new field (1) in TBL_APP_CONFIG_VAR  */
if not exists (
	select 1
	from TBL_APP_CONFIG_VAR
	where
	   lower(var_name) = lower('LarImageUploadsize')
	
)
begin
	INSERT INTO [dbo].[TBL_APP_CONFIG_VAR] ([row_id],[var_name],[datatype],[scope],[var_type],[def_value],[datatypes2app_elm],[scope2app_elm],[var_type2app_elm],[remark],[createdate])
     VALUES (705306591,'LarImageUploadsize',0,0,0,512829,268435604,268435612,268435610,'LAR Image upload size',GETDATE())
	print 'new appvariable `LarImageUploadsize` added in table TBL_APP_CONFIG_VAR';
end else
	print 'new appvariable `LarImageUploadsize` already exists in table TBL_APP_CONFIG_VAR';

go
/* new field (1) in TBL_APP_CONFIG_VAR  */
if not exists (
	select 1
	from TBL_APP_CONFIG_VAR
	where
	   lower(var_name) = lower('ClientCode')
	
)
begin
	INSERT INTO [dbo].[TBL_APP_CONFIG_VAR] ([row_id],[var_name],[datatype],[scope],[var_type],[def_value],[datatypes2app_elm],[scope2app_elm],[var_type2app_elm],[remark],[createdate])
     VALUES (805306592,'ClientCode',0,0,0,'ClientCode',268435604,268435612,268435610,'LAR Image POD ClientCode',GETDATE())
	print 'new appvariable `ClientCode` added in table TBL_APP_CONFIG_VAR';
end else
	print 'new appvariable `ClientCode` already exists in table TBL_APP_CONFIG_VAR';

go

/* new field (1) in TBL_APP_CONFIG_VAR  */
if not exists (
	select 1
	from TBL_APP_CONFIG_VAR
	where
	   lower(var_name) = lower('MediaApiUrl')
	
)
begin
	INSERT INTO [dbo].[TBL_APP_CONFIG_VAR] ([row_id],[var_name],[datatype],[scope],[var_type],[def_value],[datatypes2app_elm],[scope2app_elm],[var_type2app_elm],[remark],[createdate])
     VALUES (805306593,'MediaApiUrl',0,0,0,'http://localhost:5164',268435604,268435612,268435610,'LAR Image MediaApiUrl',GETDATE())
	print 'new appvariable `MediaApiUrl` added in table TBL_APP_CONFIG_VAR';
end else
	print 'new appvariable `MediaApiUrl` already exists in table TBL_APP_CONFIG_VAR';

go
/* new field (1) in TBL_APP_CONFIG_VAR  */
if not exists (
	select 1
	from TBL_APP_CONFIG_VAR
	where
	   lower(var_name) = lower('PODApiUrl')
	
)
begin
	INSERT INTO [dbo].[TBL_APP_CONFIG_VAR] ([row_id],[var_name],[datatype],[scope],[var_type],[def_value],[datatypes2app_elm],[scope2app_elm],[var_type2app_elm],[remark],[createdate])
     VALUES (805306594,'PODApiUrl',0,0,0,'http://localhost:5164',268435604,268435612,268435610,'LAR POD PODApiUrl',GETDATE())
	print 'new appvariable `PODApiUrl` added in table TBL_APP_CONFIG_VAR';
end else
	print 'new appvariable `PODApiUrl` already exists in table TBL_APP_CONFIG_VAR';

go