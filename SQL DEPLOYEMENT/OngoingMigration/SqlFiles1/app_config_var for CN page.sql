-- 268435605	Integer
--268435611	User Defined
--268435612	Global



INSERT INTO tbl_app_config_var
(
    row_id,
    var_name,
	datatype ,
	scope,
	var_type ,
    def_value,
	datatypes2app_elm,
	scope2app_elm ,   
	var_type2app_elm ,
    remark,
    createdate,
    updatedate,
    used_in_pgname
)
SELECT
    NEXT VALUE FOR seq_APP_CONFIG_VAR AS row_id,
    v.var_name,
	v.datatype ,
	v.scope ,   
	v.var_type, 
    v.def_value,
	v.datatypes2app_elm,
	v.scope2app_elm ,   
	v.var_type2app_elm ,
    v.remark,
    GETDATE(),
    NULL,
    v.used_in_pgname
FROM
(
    VALUES  
    ('AppVar_CN_IS_Cdt_Editable',0,0,0, 0, 'Enable / Disable create date on cn (default value 0 = false , 1 true)',268435605,268435612,268435611, 'CN'),
	('AppVar_CN_IS_CHARGES_ViSIBLE',0,0,0, 0, 'Hide / show LR charges on cn (default value 0 = false , 1 true)',268435605,268435612,268435611, 'CN'),
	('AppVar_CN_IS_CHARGES_Editable',0,0,0, 0, 'Enable / Disable LR charges on cn (default value 0 = false , 1 true)',268435605,268435612,268435611, 'CN')

) AS v (var_name,datatype,scope ,var_type, def_value, remark,datatypes2app_elm,	scope2app_elm, var_type2app_elm , used_in_pgname)
WHERE NOT EXISTS     
(				  
    SELECT 1
    FROM tbl_app_config_var t
    WHERE t.var_name = v.var_name
);


