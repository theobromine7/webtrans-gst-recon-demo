SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_create_functions
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF OBJECT_ID('dbo.lgt_fn_voucher_type','FN') IS NULL
        EXEC sys.sp_executesql N'
        CREATE FUNCTION dbo.lgt_fn_voucher_type(@vt_name varchar(100))
        RETURNS int AS
        BEGIN
            RETURN ISNULL((SELECT TOP 1 row_id FROM dbo.TBL_VOUCHERTYPE
                           WHERE UPPER(LTRIM(RTRIM(vt_name)))=UPPER(LTRIM(RTRIM(@vt_name)))
                           ORDER BY row_id),0);
        END';

    IF OBJECT_ID('dbo.lgt_fn_branch_ledger','FN') IS NULL
        EXEC sys.sp_executesql N'
        CREATE FUNCTION dbo.lgt_fn_branch_ledger(@branch_id int)
        RETURNS int AS
        BEGIN
            RETURN ISNULL((SELECT TOP 1 branches2ledgers FROM dbo.TBL_BRANCH
                           WHERE row_id=@branch_id),0);
        END';

    IF OBJECT_ID('dbo.lgt_fn_party_ledger','FN') IS NULL
        EXEC sys.sp_executesql N'
        CREATE FUNCTION dbo.lgt_fn_party_ledger(@bus_cust_id int)
        RETURNS int AS
        BEGIN
            RETURN ISNULL((SELECT TOP 1 bus_cust_ledger2ledgers FROM dbo.TBL_BUS_CUST
                           WHERE row_id=@bus_cust_id),0);
        END';

    IF OBJECT_ID('dbo.lgt_fn_charge_expense_ledger','FN') IS NULL
        EXEC sys.sp_executesql N'
        CREATE FUNCTION dbo.lgt_fn_charge_expense_ledger(@chrg_code varchar(20))
        RETURNS int AS
        BEGIN
            RETURN ISNULL((SELECT TOP 1 chrg_expenses2ledger FROM dbo.TBL_CHRG_HEAD
                           WHERE chrg_code=@chrg_code ORDER BY row_id),0);
        END';

    IF OBJECT_ID('dbo.lgt_fn_charge_income_ledger','FN') IS NULL
        EXEC sys.sp_executesql N'
        CREATE FUNCTION dbo.lgt_fn_charge_income_ledger(@chrg_code varchar(20))
        RETURNS int AS
        BEGIN
            RETURN ISNULL((SELECT TOP 1 chrg_income2ledger FROM dbo.TBL_CHRG_HEAD
                           WHERE chrg_code=@chrg_code ORDER BY row_id),0);
        END';

    IF OBJECT_ID('dbo.lgt_fn_app_var_int','FN') IS NULL
        EXEC sys.sp_executesql N'
        CREATE FUNCTION dbo.lgt_fn_app_var_int(@var_name varchar(100))
        RETURNS int AS
        BEGIN
            RETURN ISNULL((SELECT TOP 1 TRY_CONVERT(int,def_value)
                           FROM dbo.TBL_APP_CONFIG_VAR WHERE var_name=@var_name),0);
        END';

    IF OBJECT_ID('dbo.lgt_fn_app_var','FN') IS NULL
        EXEC sys.sp_executesql N'
        CREATE FUNCTION dbo.lgt_fn_app_var(@var_name varchar(100))
        RETURNS varchar(500) AS
        BEGIN
            RETURN ISNULL((SELECT TOP 1 def_value FROM dbo.TBL_APP_CONFIG_VAR
                           WHERE var_name=@var_name),'''');
        END';

    IF OBJECT_ID('dbo.lgt_fn_ledger_exists','FN') IS NULL
        EXEC sys.sp_executesql N'
        CREATE FUNCTION dbo.lgt_fn_ledger_exists(@ledger_id int)
        RETURNS bit AS
        BEGIN
            RETURN CASE WHEN @ledger_id IS NOT NULL AND @ledger_id<>0
                              AND EXISTS(SELECT 1 FROM dbo.TBL_LEDGERS WHERE row_id=@ledger_id)
                        THEN 1 ELSE 0 END;
        END';

    IF OBJECT_ID('dbo.lgt_fn_is_period_locked','FN') IS NULL
        EXEC sys.sp_executesql N'
        CREATE FUNCTION dbo.lgt_fn_is_period_locked
        (
            @vch_date datetime2,
            @branch_id int,
            @doc_type int
        )
        RETURNS bit AS
        BEGIN
            IF @vch_date IS NULL RETURN 0;
            IF EXISTS
            (
                SELECT 1 FROM dbo.TBL_TRANSACTION_DATE_LOCK l
                WHERE l.lock_date>=CONVERT(date,@vch_date)
                  AND (l.branch2branch IS NULL OR l.branch2branch=@branch_id)
                  AND (l.document_type2document_types IS NULL
                       OR l.document_type2document_types=@doc_type)
            ) RETURN 1;
            RETURN 0;
        END';

    IF OBJECT_ID('dbo.lgt_fn_edit_strategy','FN') IS NULL
        EXEC sys.sp_executesql N'
        CREATE FUNCTION dbo.lgt_fn_edit_strategy
        (
            @existing_vmaster_id int,
            @new_vch_date datetime2,
            @branch_id int,
            @doc_type int
        )
        RETURNS varchar(10) AS
        BEGIN
            IF @existing_vmaster_id IS NULL RETURN ''NEW'';
            DECLARE @old_date datetime2;
            SELECT @old_date=vch_date FROM dbo.TBL_VMASTER
            WHERE row_id=@existing_vmaster_id;
            IF dbo.lgt_fn_is_period_locked(@old_date,@branch_id,@doc_type)=1
               OR dbo.lgt_fn_is_period_locked(@new_vch_date,@branch_id,@doc_type)=1
                RETURN ''REVERSE'';
            RETURN ''REPLACE'';
        END';

    SELECT o.name AS function_name
    FROM sys.objects o
    WHERE o.type='FN'
      AND o.name IN
      (
        'lgt_fn_voucher_type','lgt_fn_branch_ledger','lgt_fn_party_ledger',
        'lgt_fn_charge_expense_ledger','lgt_fn_charge_income_ledger',
        'lgt_fn_app_var_int','lgt_fn_app_var','lgt_fn_ledger_exists',
        'lgt_fn_is_period_locked','lgt_fn_edit_strategy'
      )
    ORDER BY o.name;
END;
GO

EXEC dbo.lgt_sp_create_functions;
GO
