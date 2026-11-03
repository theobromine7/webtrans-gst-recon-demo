SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

IF TYPE_ID('dbo.LGT_VoucherLine') IS NULL
   OR OBJECT_ID('dbo.lgt_sp_post_voucher') IS NULL
   OR OBJECT_ID('dbo.vw_lgt_constants') IS NULL
BEGIN
    PRINT 'Posting framework is not installed. Deploy 1_framework first.';
    SET NOEXEC ON;
END
GO

CREATE OR ALTER PROCEDURE dbo.lgt_additional_exp_trip_posting
(
    @nLhsHeadRowId varchar(max),
    @nLoginBranch int,
    @nLoginUser int = 0
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @lhs_row_id int = TRY_CONVERT(int,@nLhsHeadRowId);
    IF @lhs_row_id IS NULL THROW 51001,'Invalid LHS row id.',1;

    DECLARE @lhs_date datetime2,@lhs_no varchar(50),@trip_additional_exp_ledger int,
            @branch_id int,@bus_acc int,@bus_dept int,@user_id int,@doc_type int,
            @voucher_type int,@fin_year int,@transaction_type int,@series_id varchar(50),
            @total_actual decimal(19,4),@vmaster_id int,@line int=0,
            @remarks varchar(max),@cancelled int=0,@reversed int=0;

    SELECT @lhs_no=h.lhs_no,@lhs_date=h.create_dt,
           @branch_id=h.lhs_org_br2branch,@bus_acc=h.lhs_created2bus_acc,
           @bus_dept=h.lhs_created2bus_dept,@user_id=h.lhs_create2user
    FROM dbo.TBL_LHS_HEAD h WHERE h.row_id=@lhs_row_id;

    IF @@ROWCOUNT=0 THROW 51002,'LHS not found for additional-expense posting.',1;

    SET @trip_additional_exp_ledger=dbo.lgt_fn_app_var_int('LGT_TRIP_ADDITIONAL_EXP_LEDGER');
    IF dbo.lgt_fn_ledger_exists(@trip_additional_exp_ledger)=0
        THROW 51003,'Trip additional-expense ledger is not linked; posting aborted.',1;

    SET @transaction_type=dbo.rwf_fn_getAppListElmRowId('TRANSACTION_TYPE','AddExp_Expence');
    SET @doc_type=dbo.rwf_fn_getAppListElmRowId('CHALLAN_DOC_TYPE','LHS');
    SET @voucher_type=dbo.lgt_fn_voucher_type('Journal');

    SELECT TOP(1) @fin_year=row_id FROM dbo.TBL_FIN_YEAR
    WHERE @lhs_date>=year1 AND @lhs_date<DATEADD(day,1,CONVERT(date,year2))
    ORDER BY year1 DESC;

    DECLARE @expense table
    (
        ledger_id int,
        actual_amount decimal(19,4),
        charge_name nvarchar(200)
    );

    INSERT INTO @expense(ledger_id,actual_amount,charge_name)
    SELECT ch.chrg_expenses2ledger,
           SUM(CONVERT(decimal(19,4),ISNULL(ae.amount,0))),
           MAX(ch.title)
    FROM dbo.TBL_LHS_ADDITIONAL_EXP ae
    JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id=ae.exp2chrghead
    WHERE ae.lhs_addexp2lhs_head=@lhs_row_id
    GROUP BY ch.chrg_expenses2ledger;

    IF EXISTS(SELECT 1 FROM @expense WHERE actual_amount<>0 AND dbo.lgt_fn_ledger_exists(ledger_id)=0)
    BEGIN
        DECLARE @bad_head nvarchar(200);
        SELECT TOP(1) @bad_head=charge_name FROM @expense
        WHERE actual_amount<>0 AND dbo.lgt_fn_ledger_exists(ledger_id)=0;
        THROW 51005,'Ledger is not available for an additional-expense charge head.',1;
    END;

    SELECT @total_actual=ISNULL(SUM(actual_amount),0) FROM @expense;

    DECLARE @own_tran bit=0;
    IF @@TRANCOUNT=0 BEGIN BEGIN TRANSACTION; SET @own_tran=1; END;

    BEGIN TRY
        IF @total_actual=0
        BEGIN
            EXEC dbo.lgt_sp_cancel_posting
                 @source_obj_id=46,@source_row_id=@lhs_row_id,
                 @reason='LHS additional-expense lines removed during repost.',
                 @user_id=@nLoginUser,@posting_purpose='TRIP_ADD_EXP',@source_detail_id=0,
                 @cancelled=@cancelled OUTPUT,@reversed=@reversed OUTPUT;
        END
        ELSE
        BEGIN
            DECLARE @lines dbo.LGT_VoucherLine;

            SET @line=1;
            INSERT INTO @lines(line_no,ledger_id,dr_cr,amount,narration)
            VALUES(@line,@trip_additional_exp_ledger,'DR',@total_actual,'Additional trip expense');

            INSERT INTO @lines(line_no,ledger_id,dr_cr,amount,narration)
            SELECT @line+ROW_NUMBER() OVER(ORDER BY ledger_id),ledger_id,'CR',
                   actual_amount,
                   'Additional trip expense - '+ISNULL(CONVERT(varchar(200),charge_name),'charge')
            FROM @expense WHERE actual_amount<>0;

            DECLARE @series table(InvoiceNumber varchar(50));
            INSERT INTO @series(InvoiceNumber)
            EXEC dbo.lgt_sp_GetCashSeriesNumber @nLoginBranch;
            SELECT TOP(1) @series_id=InvoiceNumber FROM @series;

            SET @remarks='LHS NO.- '+ISNULL(@lhs_no,'')+' ADDITIONAL TRIP EXPENSE';

            IF EXISTS(SELECT 1 FROM @lines)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher
                     @lines=@lines,@source_obj_id=46,@source_row_id=@lhs_row_id,
                     @voucher_type_id=@voucher_type,@doc_num=@lhs_no,
                     @posting_purpose='TRIP_ADD_EXP',@source_detail_id=0,
                     @branch_id=@branch_id,@dept_id=@bus_dept,@bus_acc_id=@bus_acc,
                     @user_id=@user_id,@fin_year_id=@fin_year,@vch_date=@lhs_date,
                     @vch_doc_type_id=@doc_type,@remarks=@remarks,@series_id=@series_id,
                     @on_existing='AUTO',@caller='lgt_additional_exp_trip_posting',
                     @vmaster_row_id=@vmaster_id OUTPUT;

                UPDATE dbo.TBL_VMASTER
                   SET Trans_type2app_list=@transaction_type
                 WHERE row_id=@vmaster_id;
            END;
        END;

        IF @own_tran=1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @own_tran=1 AND @@TRANCOUNT>0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END
GO

SET NOEXEC OFF;
GO
