-- 268435605	Integer
--268435611	User Defined
--268435612	Global
---------------------------------------------------------
-- CREATE SEQUENCE (if not exists)
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_APP_CONFIG_VAR')
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName='tbl_app_config_var', 
        @sSeqName='seq_APP_CONFIG_VAR';

	GRANT UPDATE ON OBJECT::seq_APP_CONFIG_VAR TO PUBLIC;

	ALTER TABLE tbl_app_config_var
	ADD CONSTRAINT DF_tbl_app_config_var_ROWID
	DEFAULT (NEXT VALUE FOR seq_APP_CONFIG_VAR) FOR row_id;
		
END
GO



IF EXISTS (SELECT 1 FROM tbl_app_config_var)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM tbl_app_config_var;

    SET @sql = 'ALTER SEQUENCE seq_APP_CONFIG_VAR RESTART WITH ' + CAST(@maxId + 1 AS VARCHAR(20));

    PRINT @sql;
    EXEC(@sql);
END
go 



MERGE tbl_app_config_var AS target
USING
(
    VALUES  
    ('AppVar_CN_IS_Cdt_Editable',0,0,0, 0, 'Enable / Disable create date on cn (default value 0 = false , 1 true)',268435605,268435612,268435611, 'CN'),
    ('AppVar_CN_IS_CHARGES_ViSIBLE',0,0,0, 0, 'Hide / show LR charges on cn (default value 0 = false , 1 true)',268435605,268435612,268435611, 'CN'),
    ('AppVar_CN_IS_CHARGES_Editable',0,0,0, 0, 'Enable / Disable LR charges on cn (default value 0 = false , 1 true)',268435605,268435612,268435611, 'CN')
) AS source (var_name,datatype,scope,var_type,def_value,remark,datatypes2app_elm,scope2app_elm,var_type2app_elm,used_in_pgname)

ON target.var_name = source.var_name

WHEN MATCHED THEN
    UPDATE SET
        datatype = source.datatype,
        scope = source.scope,
        var_type = source.var_type,
        def_value = source.def_value,
        datatypes2app_elm = source.datatypes2app_elm,
        scope2app_elm = source.scope2app_elm,
        var_type2app_elm = source.var_type2app_elm,
        remark = source.remark,
        used_in_pgname = source.used_in_pgname,
        updatedate = GETDATE()

WHEN NOT MATCHED THEN
    INSERT
    (
        var_name,
        datatype,
        scope,
        var_type,
        def_value,
        datatypes2app_elm,
        scope2app_elm,
        var_type2app_elm,
        remark,
        createdate,
        updatedate,
        used_in_pgname
    )
    VALUES
    (
        source.var_name,
        source.datatype,
        source.scope,
        source.var_type,
        source.def_value,
        source.datatypes2app_elm,
        source.scope2app_elm,
        source.var_type2app_elm,
        source.remark,
        GETDATE(),
        NULL,
        source.used_in_pgname
    );

GO
--INSERT INTO tbl_app_config_var
--(
--    row_id,
--    var_name,
--	datatype ,
--	scope,
--	var_type ,
--    def_value,
--	datatypes2app_elm,
--	scope2app_elm ,   
--	var_type2app_elm ,
--    remark,
--    createdate,
--    updatedate,
--    used_in_pgname
--)
--SELECT
--    NEXT VALUE FOR seq_APP_CONFIG_VAR AS row_id,
--    v.var_name,
--	v.datatype ,
--	v.scope ,   
--	v.var_type, 
--    v.def_value,
--	v.datatypes2app_elm,
--	v.scope2app_elm ,   
--	v.var_type2app_elm ,
--    v.remark,
--    GETDATE(),
--    NULL,
--    v.used_in_pgname
--FROM
--(
--    VALUES  
--    ('AppVar_CN_IS_Cdt_Editable',0,0,0, 0, 'Enable / Disable create date on cn (default value 0 = false , 1 true)',268435605,268435612,268435611, 'CN'),
--	('AppVar_CN_IS_CHARGES_ViSIBLE',0,0,0, 0, 'Hide / show LR charges on cn (default value 0 = false , 1 true)',268435605,268435612,268435611, 'CN'),
--	('AppVar_CN_IS_CHARGES_Editable',0,0,0, 0, 'Enable / Disable LR charges on cn (default value 0 = false , 1 true)',268435605,268435612,268435611, 'CN')

--) AS v (var_name,datatype,scope ,var_type, def_value, remark,datatypes2app_elm,	scope2app_elm, var_type2app_elm , used_in_pgname)
--WHERE NOT EXISTS     
--(				  
--    SELECT 1
--    FROM tbl_app_config_var t
--    WHERE t.var_name = v.var_name
--);


