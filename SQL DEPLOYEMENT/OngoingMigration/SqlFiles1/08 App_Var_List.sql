
 
if not exists(SELECT TOP 10 *  FROM TBL_APP_CONFIG_VAR WHERE var_name IN ('PreCntrApproverUser'))
begin
insert into TBL_APP_CONFIG_VAR (row_id,	var_name,	datatype,	scope,	var_type,	def_value	,datatypes2app_elm	,scope2app_elm,	var_type2app_elm	,remark)
select (select MAX(row_id)+1 from TBL_APP_CONFIG_VAR),	'PreCntrApproverUser'	,0	,0,	0	,'805306519,805306522,268435552',	268435604	,268435612	,268435611,''
end