SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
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

    DECLARE @ExpenseHeadId int = TRY_CONVERT(int, @nLhsHeadRowId);
    IF @ExpenseHeadId IS NULL
        THROW 51001, 'Invalid trip-expense header row id.', 1;

    DECLARE
        @sCustomErrMsg varchar(max),
        @vch_remarks varchar(max),
        @Trip_remarks varchar(max),
        @TripAdditionalExp decimal(19,4) = 0,
        @TripAdditionalExpLedger int,
        @homeCurrency int,
        @TripCurrency int,
        @exchangeamount decimal(19,6) = 0,
        @tripdate datetime2,
        @chlndate datetime2,
        @chal_createdby2branch int,
        @chal_createdfor2bus_acc int,
        @chal_createdfor2bus_dept int,
        @chal_createdby2user int,
        @PayModeType int,
        @BankLedger int,
        @BranchRowId int,
        @expenceid varchar(200),
        @vehRowid int,
        @vehNo varchar(200) = '',
        @LhsNos varchar(max) = '';

    SELECT @homeCurrency = TRY_CONVERT(int, ISNULL(def_value, 0))
    FROM dbo.TBL_APP_CONFIG_VAR
    WHERE var_name = 'LGT_HOME_CURRENCY';

    SELECT
        @PayModeType = h.payment_mode2app_elm,
        @BankLedger = ISNULL(h.bankledger2ledger, 0),
        @BranchRowId = ISNULL(h.create_branch2branch, @nLoginBranch),
        @TripCurrency = h.currency2currency,
        @chal_createdby2branch = ISNULL(h.create_branch2branch, @nLoginBranch),
        @chal_createdfor2bus_acc = h.bus_acc2acc,
        @chal_createdfor2bus_dept = h.dept2dept,
        @chal_createdby2user = ISNULL(NULLIF(h.create_user, 0), @nLoginUser),
        @chlndate = ISNULL(h.create_date, GETDATE()),
        @tripdate = ISNULL(h.create_date, GETDATE()),
        @expenceid = h.expense_id,
        @Trip_remarks = ISNULL(h.description, ''),
        @vehRowid = ISNULL(h.vehicle2vehicle_master, 0),
        @exchangeamount = ISNULL(NULLIF(CONVERT(decimal(19,6), h.exc_rate), 0), 0)
    FROM dbo.TBL_TRIP_EXPENSE_HEAD AS h
    WHERE h.row_id = @ExpenseHeadId;

    IF @@ROWCOUNT = 0
        THROW 51002, 'Trip-expense header was not found.', 1;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.TBL_TRIP_EXPENSE_DETAILS
        WHERE tripdetexp2tripexpehead = @ExpenseHeadId
          AND ISNULL(amount, 0) <> 0
    )
        THROW 51003, 'Trip-expense details are not available for posting.', 1;

    SELECT @LhsNos = STRING_AGG(CONVERT(varchar(max), x.lhs_no), ', ')
    FROM
    (
        SELECT DISTINCT LTRIM(RTRIM(l.lhs_no)) AS lhs_no
        FROM dbo.TBL_TRIP_EXPENSE_DETAILS AS d
        INNER JOIN dbo.TBL_LHS_HEAD AS l
            ON l.row_id = d.lhs_id2lhs_head
        WHERE d.tripdetexp2tripexpehead = @ExpenseHeadId
          AND NULLIF(LTRIM(RTRIM(l.lhs_no)), '') IS NOT NULL
    ) AS x;

    SELECT @vehNo = ISNULL(v.rto_no, '')
    FROM dbo.TBL_VEHICLE_MASTER AS v
    WHERE v.row_id = @vehRowid;

    SELECT @TripAdditionalExp =
        SUM(CONVERT(decimal(19,4), ISNULL(d.amount, 0)))
    FROM dbo.TBL_TRIP_EXPENSE_DETAILS AS d
    WHERE d.tripdetexp2tripexpehead = @ExpenseHeadId;

    IF ISNULL(@TripAdditionalExp, 0) = 0
        RETURN;

    IF ISNULL(@TripCurrency, 0) = 0
        SET @TripCurrency = @homeCurrency;

    IF @TripCurrency = @homeCurrency
        SET @exchangeamount = 1;
    ELSE IF ISNULL(@exchangeamount, 0) = 0
    BEGIN
        SELECT TOP (1)
            @exchangeamount = CONVERT(decimal(19,6), ISNULL(fr.exchange_rate, 0))
        FROM dbo.tbl_forex_rate AS fr
        WHERE fr.from_currency2currency = @TripCurrency
          AND fr.to_currency2currency = @homeCurrency
          AND fr.rate_date >= CONVERT(date, @tripdate)
          AND fr.rate_date < DATEADD(day, 1, CONVERT(date, @tripdate))
        ORDER BY fr.rate_date DESC;

        IF ISNULL(@exchangeamount, 0) = 0
            THROW 51004, 'Selected currency exchange rate is not available.', 1;
    END;

    DECLARE @ExpenseLedger TABLE
    (
        ledger_id int,
        amount decimal(19,4),
        charge_name nvarchar(200)
    );

    INSERT INTO @ExpenseLedger (ledger_id, amount, charge_name)
    SELECT
        ch.chrg_expenses2ledger,
        SUM(CONVERT(decimal(19,4), ISNULL(d.amount, 0))),
        MAX(ch.title)
    FROM dbo.TBL_TRIP_EXPENSE_DETAILS AS d
    INNER JOIN dbo.TBL_CHRG_HEAD AS ch
        ON ch.row_id = d.charge2charge_head
    WHERE d.tripdetexp2tripexpehead = @ExpenseHeadId
    GROUP BY ch.chrg_expenses2ledger;

    IF EXISTS
    (
        SELECT 1
        FROM @ExpenseLedger AS e
        WHERE ISNULL(e.amount, 0) <> 0
          AND
          (
              ISNULL(e.ledger_id, 0) = 0
              OR NOT EXISTS
                 (
                     SELECT 1
                     FROM dbo.tbl_ledgers AS l
                     WHERE l.row_id = e.ledger_id
                 )
          )
    )
        THROW 51005, 'Ledger is not available for an additional-expense detail charge head.', 1;

    IF ABS
    (
        ISNULL((SELECT SUM(amount) FROM @ExpenseLedger), 0)
        - @TripAdditionalExp
    ) > 0.01
        THROW 51006, 'Trip-expense header/detail ledger total mismatch.', 1;

    DECLARE @branchledger int = 0;
    SELECT @branchledger = ISNULL(b.branches2ledgers, 0)
    FROM dbo.TBL_BRANCH AS b
    WHERE b.row_id = @BranchRowId;

    IF @PayModeType = 268435632 -- CASH
        SET @TripAdditionalExpLedger = @branchledger;
    ELSE
        SET @TripAdditionalExpLedger = @BankLedger;

    IF ISNULL(@TripAdditionalExpLedger, 0) = 0
       OR NOT EXISTS
          (
              SELECT 1
              FROM dbo.tbl_ledgers
              WHERE row_id = @TripAdditionalExpLedger
          )
        THROW 51007, 'Cash/bank ledger is not available for the selected payment mode.', 1;

    SET @vch_remarks =
        'Memo Vch NO.- ' + ISNULL(NULLIF(@expenceid, ''), CONVERT(varchar(20), @ExpenseHeadId))
        + ', LHS No : ' + ISNULL(@LhsNos, '')
        + ', Veh No : ' + ISNULL(@vehNo, '')
        + ', Description : ' + ISNULL(@Trip_remarks, '');

    DECLARE
        @AddExpType int = dbo.rwf_fn_getAppListElmRowId('TRANSACTION_TYPE', 'AddExp_Expence'),
        @vmaster_row_id int,
        @vmaster2vouchertype int,
        @vch_doc_type2app_elm int,
        @finYearID int,
        @series_idAddexp varchar(50),
        @Debit_RowID int = 268435687,
        @Credit_RowID int = 268435634,
        @vdetails_row_id int,
        @own_transaction bit = 0;

    SELECT @vch_doc_type2app_elm = e.row_id
    FROM dbo.TBL_APP_LIST_ELM AS e
    WHERE e.elm_ref = 'LHS'
      AND e.list_elm2app_list IN
          (
              SELECT l.row_id
              FROM dbo.TBL_APP_LIST AS l
              WHERE l.list_ref = 'CHALLAN_DOC_TYPE'
          );

    SELECT @vmaster2vouchertype = vt.row_id
    FROM dbo.TBL_VOUCHERTYPE AS vt
    WHERE vt.vt_name = 'Journal';

    SELECT @finYearID = h.fin_year2fin_year
    FROM dbo.TBL_TRIP_EXPENSE_HEAD AS h
    WHERE h.row_id = @ExpenseHeadId;

    IF ISNULL(@finYearID, 0) = 0
    BEGIN
        SELECT TOP (1) @finYearID = fy.row_id
        FROM dbo.TBL_FIN_YEAR AS fy
        WHERE @chlndate >= fy.year1
          AND @chlndate < DATEADD(day, 1, CONVERT(date, fy.year2))
        ORDER BY fy.year1 DESC;
    END;

    DECLARE @series TABLE (InvoiceNumber varchar(50));
    INSERT INTO @series (InvoiceNumber)
    EXEC dbo.lgt_sp_GetCashSeriesNumber @nLoginBranch;
    SELECT TOP (1) @series_idAddexp = InvoiceNumber FROM @series;

    IF @@TRANCOUNT = 0
    BEGIN
        BEGIN TRANSACTION;
        SET @own_transaction = 1;
    END;

    BEGIN TRY
        /* Remove the previous posting for the same source and voucher type. */
        DELETE ref
        FROM dbo.[TBL_REFERENCE ] AS ref
        INNER JOIN dbo.TBL_VOUCHER_DETAIL AS vd
            ON vd.row_id = ref.ref_vch_no2voucherdetail
        INNER JOIN dbo.TBL_VMASTER AS vm
            ON vm.row_id = vd.voucherdetail2vmaster
        WHERE vm.vmaster2vouchertype = @vmaster2vouchertype
          AND vm._f_row_id = @ExpenseHeadId
          AND vm._f_obj_id = 146;

        DELETE vd
        FROM dbo.TBL_VOUCHER_DETAIL AS vd
        INNER JOIN dbo.TBL_VMASTER AS vm
            ON vm.row_id = vd.voucherdetail2vmaster
        WHERE vm.vmaster2vouchertype = @vmaster2vouchertype
          AND vm._f_row_id = @ExpenseHeadId
          AND vm._f_obj_id = 146;

        DELETE vm
        FROM dbo.TBL_VMASTER AS vm
        WHERE vm.vmaster2vouchertype = @vmaster2vouchertype
          AND vm._f_row_id = @ExpenseHeadId
          AND vm._f_obj_id = 146;

        EXEC dbo.sp_CreateRowID 1, 133, @vmaster_row_id OUTPUT;

        INSERT INTO dbo.TBL_VMASTER
        (
            row_id, vch_date, vch_remarks, create_date, doc_num,
            vmaster2vouchertype, vmaster2branch, vmaster2busdept,
            vch_createdfor2bus_acc, vch_createdby2user,
            vch_belongs2fin_year, vch_status2app_elm, series_id,
            vch_doc_type2app_elm, is_edit, _f_row_id, _f_obj_id,
            exchange_rate, vmaster2currency, transactiontype2applist
        )
        VALUES
        (
            @vmaster_row_id, @chlndate, @vch_remarks, GETDATE(),
            ISNULL(NULLIF(@expenceid, ''), CONVERT(varchar(20), @ExpenseHeadId)),
            @vmaster2vouchertype, @chal_createdby2branch,
            @chal_createdfor2bus_dept, @chal_createdfor2bus_acc,
            @chal_createdby2user, @finYearID, 268435647,
            @series_idAddexp, @vch_doc_type2app_elm, 0,
            @ExpenseHeadId, 146, @exchangeamount, @TripCurrency, @AddExpType
        );

        EXEC dbo.sp_CreateRowID 1, 134, @vdetails_row_id OUTPUT;

        INSERT INTO dbo.TBL_VOUCHER_DETAIL
        (
            row_id, amount, voucherdetail2vmaster, voucherdetail2ledgers,
            vch_amt_type2app_elm, narration, actual_amount, exchange_rate
        )
        VALUES
        (
            @vdetails_row_id,
            @TripAdditionalExp * @exchangeamount,
            @vmaster_row_id,
            @TripAdditionalExpLedger,
            @Credit_RowID,
            'CREDIT',
            @TripAdditionalExp,
            @exchangeamount
        );

        DECLARE
            @AddExpLedger int,
            @AddExpAmount decimal(19,4),
            @ChargeHeadName nvarchar(200);

        DECLARE curAddExp CURSOR LOCAL FAST_FORWARD FOR
            SELECT ledger_id, amount, charge_name
            FROM @ExpenseLedger
            WHERE ISNULL(amount, 0) <> 0
            ORDER BY ledger_id;

        OPEN curAddExp;
        FETCH NEXT FROM curAddExp
            INTO @AddExpLedger, @AddExpAmount, @ChargeHeadName;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            EXEC dbo.sp_CreateRowID 1, 134, @vdetails_row_id OUTPUT;

            INSERT INTO dbo.TBL_VOUCHER_DETAIL
            (
                row_id, amount, voucherdetail2vmaster,
                voucherdetail2ledgers, vch_amt_type2app_elm,
                narration, actual_amount, exchange_rate
            )
            VALUES
            (
                @vdetails_row_id,
                @AddExpAmount * @exchangeamount,
                @vmaster_row_id,
                @AddExpLedger,
                @Debit_RowID,
                'DEBIT - ' + ISNULL(CONVERT(varchar(200), @ChargeHeadName), 'Additional expense'),
                @AddExpAmount,
                @exchangeamount
            );

            FETCH NEXT FROM curAddExp
                INTO @AddExpLedger, @AddExpAmount, @ChargeHeadName;
        END;

        CLOSE curAddExp;
        DEALLOCATE curAddExp;

        IF @own_transaction = 1
            COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'curAddExp') >= 0
        BEGIN
            CLOSE curAddExp;
            DEALLOCATE curAddExp;
        END;

        IF @own_transaction = 1 AND XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO
