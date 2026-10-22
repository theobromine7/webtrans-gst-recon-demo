CREATE OR ALTER PROCEDURE dbo.lgt_sp_createappvar_script
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

	declare  @STRING int      = dbo.rwf_fn_getAppListElmRowId('DATA_TYPES','STRING');
		declare  @SYSTEM_DEFINED int      = dbo.rwf_fn_getAppListElmRowId('VARIABLE_TYPE','SYSTEM_DEFINED');	
		declare  @GLOBAL int      = dbo.rwf_fn_getAppListElmRowId('VARIABLE_SCOPE','GLOBAL');
    DECLARE @AppVariables TABLE
    (
        var_name  varchar(80)  NOT NULL PRIMARY KEY,
        def_value varchar(150) NOT NULL,
        remark    varchar(250) NULL,
        used_in_pgname varchar(250) NULL
    );

    INSERT INTO @AppVariables (var_name, def_value, remark, used_in_pgname)
    VALUES
        ('CHECKEWAYBINNNO_TS_HEAD', '0', 'Enable/disable e-way bill validation in TS head.', NULL),
        ('CHECKGDM_EWAYBILL', '0', 'Enable/disable e-way bill validation in GDM.', NULL),
        ('LGT_GDM_NUM_SCHEME_PADSIZE', '5', 'Padding size for the GDM number scheme.', 'GDM Page'),
        ('LGT_LHS_NUM_SCHEME_PADSIZE', '5', 'Padding size for the LHS number scheme.', 'LHS Migrated Page');

    BEGIN TRANSACTION;

    INSERT INTO dbo.tbl_app_config_var
    (
        row_id,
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
    OUTPUT inserted.var_name, inserted.row_id, inserted.def_value
    SELECT
        NEXT VALUE FOR dbo.seq_APP_CONFIG_VAR,
        source.var_name,
        0,
        0,
        0,
        source.def_value,
        @STRING, -- STRING
        @SYSTEM_DEFINED, -- SYSTEM_DEFINED
        @GLOBAL, -- GLOBAL
        source.remark,
        SYSDATETIME(),
        SYSDATETIME(),
        source.used_in_pgname
    FROM @AppVariables AS source
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dbo.tbl_app_config_var WITH (UPDLOCK, HOLDLOCK)
        WHERE var_name = source.var_name
    );

    COMMIT TRANSACTION;
END;
GO
