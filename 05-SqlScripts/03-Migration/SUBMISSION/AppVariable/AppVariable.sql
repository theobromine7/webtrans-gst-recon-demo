
/* new field (1) in TBL_APP_CONFIG_VAR  */
if not exists (
	select 1
	from TBL_APP_CONFIG_VAR
	where
	   lower(var_name) = lower('LarImageUploadsize')
	
)
begin
	INSERT INTO [dbo].[TBL_APP_CONFIG_VAR] ([row_id],[var_name],[datatype],[scope],[var_type],[def_value],[datatypes2app_elm],[scope2app_elm],[var_type2app_elm],[remark],[createdate])
     VALUES ((select max(row_id) from [TBL_APP_CONFIG_VAR] )+1,'LarImageUploadsize',0,0,0,512829,268435604,268435612,268435610,'LAR Image upload size',GETDATE())
	print 'new appvariable `LarImageUploadsize` added in table TBL_APP_CONFIG_VAR';
end else
	print 'new appvariable `LarImageUploadsize` already exists in table TBL_APP_CONFIG_VAR';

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
     VALUES ((select max(row_id) from [TBL_APP_CONFIG_VAR] )+1,'MediaApiUrl',0,0,0,'http://37.27.143.246:5646',268435604,268435612,268435610,'LAR Image MediaApiUrl',GETDATE())
	print 'new appvariable `MediaApiUrl` added in table TBL_APP_CONFIG_VAR';
end else
	print 'new appvariable `MediaApiUrl` already exists in table TBL_APP_CONFIG_VAR';

go




/* new field (1) in TBL_APP_CONFIG_VAR  */
if not exists (
	select 1
	from TBL_APP_CONFIG_VAR
	where
	   lower(var_name) = lower('JWF_GST_STATE_COMPARE')
	
)
begin
	INSERT INTO [dbo].[TBL_APP_CONFIG_VAR] ([row_id],[var_name],[datatype],[scope],[var_type],[def_value],[datatypes2app_elm],[scope2app_elm],[var_type2app_elm],[remark],[createdate])
     VALUES ((select max(row_id) from [TBL_APP_CONFIG_VAR] )+1,'JWF_GST_STATE_COMPARE',0,0,0,1,268435605,268435612,268435610,N'',GETDATE())
	print 'new appvariable `JWF_GST_STATE_COMPARE` added in table TBL_APP_CONFIG_VAR';
end else
	print 'new appvariable `JWF_GST_STATE_COMPARE` already exists in table TBL_APP_CONFIG_VAR';

go


/* new field (1) in TBL_APP_CONFIG_VAR  */
if not exists (
	select 1
	from TBL_APP_CONFIG_VAR
	where
	   lower(var_name) = lower('ONELRONECASHBILL')
	
)
begin
	INSERT INTO [dbo].[TBL_APP_CONFIG_VAR] ([row_id],[var_name],[datatype],[scope],[var_type],[def_value],[datatypes2app_elm],[scope2app_elm],[var_type2app_elm],[remark],[createdate])
     VALUES ((select max(row_id) from [TBL_APP_CONFIG_VAR] )+1,'ONELRONECASHBILL',0,0,0,0,268435605,268435612,268435610,'11',GETDATE())
	print 'new appvariable `ONELRONECASHBILL` added in table TBL_APP_CONFIG_VAR';
end else
	print 'new appvariable `ONELRONECASHBILL` already exists in table TBL_APP_CONFIG_VAR';

go


/* new field (1) in TBL_APP_CONFIG_VAR  */
if not exists (
	select 1
	from TBL_APP_CONFIG_VAR
	where
	   lower(var_name) = lower('JWF-BUS-ACC-STATE')
	
)
begin
	INSERT INTO [dbo].[TBL_APP_CONFIG_VAR] ([row_id],[var_name],[datatype],[scope],[var_type],[def_value],[datatypes2app_elm],[scope2app_elm],[var_type2app_elm],[remark],[createdate])
     VALUES ((select max(row_id) from [TBL_APP_CONFIG_VAR] )+1,'JWF-BUS-ACC-STATE',0,0,0,268435457,268435605,268435612,268435610,N'',GETDATE())
	print 'new appvariable `JWF-BUS-ACC-STATE` added in table TBL_APP_CONFIG_VAR';
end else
	print 'new appvariable `JWF-BUS-ACC-STATE` already exists in table TBL_APP_CONFIG_VAR';

go

/* new field (1) in TBL_APP_CONFIG_VAR  */
if not exists (
	select 1
	from TBL_APP_CONFIG_VAR
	where
	   lower(var_name) = lower('JWF-APPLY-GST')
	
)
begin
	INSERT INTO [dbo].[TBL_APP_CONFIG_VAR] ([row_id],[var_name],[datatype],[scope],[var_type],[def_value],[datatypes2app_elm],[scope2app_elm],[var_type2app_elm],[remark],[createdate])
     VALUES ((select max(row_id) from [TBL_APP_CONFIG_VAR] )+1,'JWF-APPLY-GST',0,0,0,1,268435604,268435610,268435612,'GST calculations to be applied or not',GETDATE())
	print 'new appvariable `JWF-APPLY-GST` added in table TBL_APP_CONFIG_VAR';
end else
	print 'new appvariable `JWF-APPLY-GST` already exists in table TBL_APP_CONFIG_VAR';

go





	

	

