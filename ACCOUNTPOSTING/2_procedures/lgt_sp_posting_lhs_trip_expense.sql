
CREATE OR ALTER PROCEDURE dbo.lgt_sp_posting_lhs_trip_expense
    @nLhsHeadRowId int,
    @nLoginBranch int,
    @nLoginAccount int,
    @nLoginUser int,
    @LoginDeptID int,
    @finYearID int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @own bit = CASE WHEN @@TRANCOUNT = 0 THEN 1 ELSE 0 END,
            @lhsno varchar(100), @vehicle int, @vehicleNo varchar(100),
            @vehicleLedger int, @vendor int, @vendorLedger int, @creditLedger int,
            @ownership varchar(100), @cashLedger int, @voucherType int, @docType int,
            @purpose int, @oldPurpose int, @oldTransactionType int,
            @voucherDate datetime2, @voucherId int, @total decimal(19,4),
            @lockResult int, @resource nvarchar(255), @message varchar(500);

    BEGIN TRY
        IF @own = 1 BEGIN TRANSACTION;

        SET @resource = N'LGT_POST_DOC_46_' + CONVERT(nvarchar(20), @nLhsHeadRowId);
        EXEC @lockResult = sys.sp_getapplock
             @Resource = @resource,
             @LockMode = 'Exclusive',
             @LockOwner = 'Transaction',
             @LockTimeout = 15000;
        IF @lockResult < 0 THROW 52400, 'LHS expense posting is busy; try again.', 1;

        SELECT
            @lhsno = h.lhs_no,
            @vehicle = h.veh_no2vehicle_master,
            @vehicleNo = COALESCE(v.rto_no, h.veh_no),
            @vehicleLedger = ISNULL(v.veh2ledger, 0),
            @vendor = COALESCE(NULLIF(h.lhs_veh_vendor2bus_cust, 0), NULLIF(v.veh_vendor2account, 0)),
            @ownership = UPPER(COALESCE(NULLIF(ho.elm_ref, ''), NULLIF(ho.name, ''),
                                        NULLIF(vo.elm_ref, ''), NULLIF(vo.name, ''), ''))
        FROM dbo.TBL_LHS_HEAD h
        LEFT JOIN dbo.TBL_VEHICLE_MASTER v ON v.row_id = h.veh_no2vehicle_master
        LEFT JOIN dbo.TBL_APP_LIST_ELM ho ON ho.row_id = h.lhs_veh_owner_type2app_elm
        LEFT JOIN dbo.TBL_APP_LIST_ELM vo ON vo.row_id = v.vehicle_ownership2app_elm
        WHERE h.row_id = @nLhsHeadRowId;

        IF @lhsno IS NULL THROW 52401, 'LHS not found for expense posting.', 1;

        SET @vendorLedger = dbo.lgt_fn_party_ledger(@vendor);
        SET @creditLedger = CASE
            WHEN @ownership LIKE '%OWN%' OR @ownership LIKE '%COMPANY%'
                THEN @vehicleLedger
            ELSE @vendorLedger
        END;

        UPDATE dbo.TBL_TRIP_EXPENSE_DETAILS
           SET lhs_id2lhs_head = @nLhsHeadRowId
        WHERE ISNULL(lhs_id2lhs_head, 0) <= 0
          AND Doc_Id = @nLhsHeadRowId
          AND Doc_Type2app_list = dbo.rwf_fn_getAppListElmRowId('CHALLAN_DOC_TYPE', 'LHS');

        SELECT @purpose = e.row_id
        FROM dbo.TBL_APP_LIST l
        JOIN dbo.TBL_APP_LIST_ELM e ON e.list_elm2app_list = l.row_id
        WHERE l.list_ref = 'TRANS_ADV_TYPE' AND e.elm_ref = 'TRIP_EXPENSE';

        SELECT @oldPurpose = e.row_id
        FROM dbo.TBL_APP_LIST l
        JOIN dbo.TBL_APP_LIST_ELM e ON e.list_elm2app_list = l.row_id
        WHERE l.list_ref = 'TRANS_ADV_TYPE' AND e.elm_ref = 'TRIP_ADD_EXP';

        SET @oldTransactionType = dbo.rwf_fn_getAppListElmRowId('TRANSACTION_TYPE', 'AddExp_Expence');
        SET @voucherType = dbo.lgt_fn_voucher_type('Journal');
        SET @docType = dbo.rwf_fn_getAppListElmRowId('CHALLAN_DOC_TYPE', 'LHS');

        IF ISNULL(@purpose, 0) <= 0 OR ISNULL(@voucherType, 0) <= 0 OR ISNULL(@docType, 0) <= 0
            THROW 52402, 'LHS expense posting configuration is missing.', 1;

        IF EXISTS
        (
            SELECT 1
            FROM dbo.TBL_VMASTER v
            JOIN dbo.TBL_VOUCHERTYPE t ON t.row_id = v.vmaster2vouchertype
            JOIN dbo.TBL_VOUCHER_DETAIL d ON d.voucherdetail2vmaster = v.row_id
            JOIN dbo.TBL_APP_CONFIG_VAR c
              ON c.var_name = 'LGT_TRIP_ADDITIONAL_EXP_LEDGER'
             AND d.voucherdetail2ledgers = TRY_CONVERT(int, c.def_value)
            WHERE v._f_obj_id = 46
              AND v._f_row_id = @nLhsHeadRowId
              AND v.Trans_type2app_list IS NULL
              AND UPPER(t.vt_name) = 'PURCHASE'
        )
            THROW 52407, 'An untyped LHS purchase voucher may contain legacy expense posting; review it before reposting.', 1;

        DECLARE @old TABLE(row_id int PRIMARY KEY);

        INSERT INTO @old(row_id)
        SELECT v.row_id
        FROM dbo.TBL_VMASTER v WITH (UPDLOCK, HOLDLOCK)
        WHERE v._f_obj_id = 46
          AND v._f_row_id = @nLhsHeadRowId
          AND
          (
              v.Trans_type2app_list IN (@purpose, @oldPurpose)
              OR (ISNULL(@oldTransactionType, 0) > 0 AND v.Trans_type2app_list = @oldTransactionType)
          );

        IF EXISTS
        (
            SELECT 1
            FROM @old o
            JOIN dbo.TBL_VMASTER v ON v.row_id = o.row_id
            WHERE dbo.lgt_fn_is_period_locked(v.vch_date, v.vmaster2branch, v.vch_doc_type2app_elm) = 1
        )
            THROW 52403, 'An existing LHS expense voucher belongs to a locked period.', 1;

        EXEC sys.sp_set_session_context N'lgt_allow_sealed_edit', 1;

        DELETE r
        FROM dbo.[TBL_REFERENCE ] r
        JOIN dbo.TBL_VOUCHER_DETAIL d ON d.row_id = r.ref_vch_no2voucherdetail
        JOIN @old o ON o.row_id = d.voucherdetail2vmaster;

        DELETE d
        FROM dbo.TBL_VOUCHER_DETAIL d
        JOIN @old o ON o.row_id = d.voucherdetail2vmaster;

        DELETE v
        FROM dbo.TBL_VMASTER v
        JOIN @old o ON o.row_id = v.row_id;

        EXEC sys.sp_set_session_context N'lgt_allow_sealed_edit', 0;

        SELECT
            @total = ISNULL(SUM(CONVERT(decimal(19,4), ISNULL(amount, 0))), 0),
            @voucherDate = ISNULL(MAX(transaction_date), SYSDATETIME())
        FROM dbo.TBL_TRIP_EXPENSE_DETAILS
        WHERE lhs_id2lhs_head = @nLhsHeadRowId
          AND ISNULL(IsExcluded, 0) = 0
          AND ISNULL(amount, 0) > 0;

        IF EXISTS
        (
            SELECT 1
            FROM dbo.TBL_TRIP_EXPENSE_DETAILS
            WHERE lhs_id2lhs_head = @nLhsHeadRowId
              AND ISNULL(IsExcluded, 0) = 0
              AND amount < 0
        )
            THROW 52406, 'LHS expense amount cannot be negative.', 1;

        IF @total > 0
        BEGIN
            IF EXISTS
            (
                SELECT 1
                FROM dbo.TBL_TRIP_EXPENSE_DETAILS e
                LEFT JOIN dbo.TBL_CHRG_HEAD c ON c.row_id = e.charge2charge_head
                LEFT JOIN dbo.TBL_LEDGERS l ON l.row_id = c.chrg_expenses2ledger
                LEFT JOIN dbo.TBL_APP_LIST_ELM p ON p.row_id = e.payment_mode2app_elm
                WHERE e.lhs_id2lhs_head = @nLhsHeadRowId
                  AND ISNULL(e.IsExcluded, 0) = 0
                  AND ISNULL(e.amount, 0) > 0
                  AND (l.row_id IS NULL OR p.row_id IS NULL)
            )
                THROW 52404, 'Expense charge ledger or payment mode is missing.', 1;

            IF EXISTS
            (
                SELECT 1
                FROM dbo.TBL_TRIP_EXPENSE_DETAILS e
                JOIN dbo.TBL_APP_LIST_ELM p ON p.row_id = e.payment_mode2app_elm
                WHERE e.lhs_id2lhs_head = @nLhsHeadRowId
                  AND ISNULL(e.IsExcluded, 0) = 0
                  AND ISNULL(e.amount, 0) > 0
                  AND dbo.lgt_fn_ledger_exists
                  (
                      CASE
                          WHEN UPPER(ISNULL(p.elm_ref, p.name)) IN ('CASH', 'CASH1')
                              THEN dbo.lgt_fn_branch_ledger(COALESCE(NULLIF(e.create_branch2branch, 0), @nLoginBranch))
                          WHEN UPPER(ISNULL(p.elm_ref, p.name)) = 'CREDIT'
                              THEN @creditLedger
                          ELSE e.bankledger2ledger
                      END
                  ) = 0
            )
                THROW 52405,
                    'Expense payment ledger is missing. OWN/COMPANY requires vehicle ledger; MARKET/ATTACHED requires vendor ledger.', 1;

            DECLARE @lines dbo.LGT_VoucherLine;

            INSERT INTO @lines(line_no, ledger_id, dr_cr, amount, narration)
            SELECT
                ROW_NUMBER() OVER (ORDER BY e.row_id),
                c.chrg_expenses2ledger,
                'DR',
                CONVERT(decimal(19,4), e.amount),
                LEFT('Trip Expense Debit - ' + ISNULL(c.title, 'Expense') + ' ' + ISNULL(e.description, ''), 500)
            FROM dbo.TBL_TRIP_EXPENSE_DETAILS e
            JOIN dbo.TBL_CHRG_HEAD c ON c.row_id = e.charge2charge_head
            WHERE e.lhs_id2lhs_head = @nLhsHeadRowId
              AND ISNULL(e.IsExcluded, 0) = 0
              AND ISNULL(e.amount, 0) > 0;

            DECLARE @offset int = (SELECT ISNULL(MAX(line_no), 0) FROM @lines);

            INSERT INTO @lines(line_no, ledger_id, dr_cr, amount, narration)
            SELECT
                @offset + ROW_NUMBER() OVER (ORDER BY q.ledger_id),
                q.ledger_id,
                'CR',
                q.amount,
                q.narration
            FROM
            (
                SELECT
                    CASE
                        WHEN UPPER(ISNULL(p.elm_ref, p.name)) IN ('CASH', 'CASH1')
                            THEN dbo.lgt_fn_branch_ledger(COALESCE(NULLIF(e.create_branch2branch, 0), @nLoginBranch))
                        WHEN UPPER(ISNULL(p.elm_ref, p.name)) = 'CREDIT'
                            THEN @creditLedger
                        ELSE e.bankledger2ledger
                    END ledger_id,
                    SUM(CONVERT(decimal(19,4), e.amount)) amount,
                    CASE
                        WHEN UPPER(ISNULL(p.elm_ref, p.name)) IN ('CASH', 'CASH1')
                            THEN 'Trip Expense Credit - Cash'
                        WHEN UPPER(ISNULL(p.elm_ref, p.name)) = 'CREDIT'
                             AND (@ownership LIKE '%OWN%' OR @ownership LIKE '%COMPANY%')
                            THEN 'Trip Expense Credit - Vehicle'
                        WHEN UPPER(ISNULL(p.elm_ref, p.name)) = 'CREDIT'
                            THEN 'Trip Expense Credit - Vendor'
                        ELSE 'Trip Expense Credit - Bank'
                    END narration
                FROM dbo.TBL_TRIP_EXPENSE_DETAILS e
                JOIN dbo.TBL_APP_LIST_ELM p ON p.row_id = e.payment_mode2app_elm
                WHERE e.lhs_id2lhs_head = @nLhsHeadRowId
                  AND ISNULL(e.IsExcluded, 0) = 0
                  AND ISNULL(e.amount, 0) > 0
                GROUP BY
                    CASE
                        WHEN UPPER(ISNULL(p.elm_ref, p.name)) IN ('CASH', 'CASH1')
                            THEN dbo.lgt_fn_branch_ledger(COALESCE(NULLIF(e.create_branch2branch, 0), @nLoginBranch))
                        WHEN UPPER(ISNULL(p.elm_ref, p.name)) = 'CREDIT'
                            THEN @creditLedger
                        ELSE e.bankledger2ledger
                    END,
                    CASE
                        WHEN UPPER(ISNULL(p.elm_ref, p.name)) IN ('CASH', 'CASH1')
                            THEN 'Trip Expense Credit - Cash'
                        WHEN UPPER(ISNULL(p.elm_ref, p.name)) = 'CREDIT'
                             AND (@ownership LIKE '%OWN%' OR @ownership LIKE '%COMPANY%')
                            THEN 'Trip Expense Credit - Vehicle'
                        WHEN UPPER(ISNULL(p.elm_ref, p.name)) = 'CREDIT'
                            THEN 'Trip Expense Credit - Vendor'
                        ELSE 'Trip Expense Credit - Bank'
                    END
            ) q;

            SET @message = 'Trip Expense LHS: ' + @lhsno
                         + ' Vehicle: ' + ISNULL(@vehicleNo, '')
                         + CASE WHEN @ownership LIKE '%OWN%' OR @ownership LIKE '%COMPANY%'
                                THEN ' Credit: Vehicle' ELSE ' Credit: Vendor' END;

            EXEC dbo.lgt_sp_post_voucher
                 @lines = @lines,
                 @source_obj_id = 46,
                 @source_row_id = @nLhsHeadRowId,
                 @voucher_type_id = @voucherType,
                 @doc_num = @lhsno,
                 @posting_purpose = 'TRIP_EXPENSE',
                 @source_detail_id = 0,
                 @branch_id = @nLoginBranch,
                 @dept_id = @LoginDeptID,
                 @bus_acc_id = @nLoginAccount,
                 @user_id = @nLoginUser,
                 @fin_year_id = @finYearID,
                 @vch_date = @voucherDate,
                 @vch_doc_type_id = @docType,
                 @remarks = @message,
                 @on_existing = 'AUTO',
                 @caller = 'lgt_sp_posting_lhs_trip_expense',
                 @vmaster_row_id = @voucherId OUTPUT;

            UPDATE dbo.TBL_VMASTER
               SET _f_obj_id = 46,
                   _f_row_id = @nLhsHeadRowId,
                   source_detail_id = 0
            WHERE row_id = @voucherId;
        END;

        IF @own = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        EXEC sys.sp_set_session_context N'lgt_allow_sealed_edit', 0;
        IF @own = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
