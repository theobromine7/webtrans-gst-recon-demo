

create or ALTER   PROCEDURE [dbo].[lgt_sp_account_posting_settlement_lr]

(

    @settHead       int,

    @LoginBranchID  int,

    @LoginDeptID    int,

    @LoginAccountID int,

    @LoginUserID    int,

    @finYearID      int,

    @isNew          int,

    @LoginGodownId  int = NULL

)

AS

BEGIN

    SET NOCOUNT ON;

    SET XACT_ABORT ON;



    DECLARE @OBJ_ID int = 131;     -- tbl_receipts_head



    DECLARE @settlement_no varchar(50), @entry_date datetime2, @remark varchar(150),

            @is_final int, @party_id int, @settlement_by int,

            @branch_ledger int, @vt_receipt int, @doc_type int,

            @booking_bp int, @to_pay int, @credit_mode int,

            @return_t int, @rto_t int, @delivery_done int, @cash_mode int,

            @stop_cash_check int, @adhock int,

            @vmaster_id int;



    ------------------------------------------------------------------ source

    SELECT TOP 1 @settlement_no = settlement_no,

                 @entry_date    = entry_date,

                 @remark        = remark,

                 @is_final      = ISNULL(isFinal,0),

                 @party_id      = set_for2bus_cust,

                 @settlement_by = settlement_by

    FROM   dbo.tbl_settlement_head        -- no NOLOCK: this is the money

    WHERE  row_id = @settHead;



    IF @@ROWCOUNT = 0 THROW 51001, 'Settlement not found.', 1;

    IF @entry_date IS NULL THROW 51002, 'Settlement entry date is missing.', 1;



    SET @vt_receipt   = dbo.lgt_fn_voucher_type('Receipt');

    SET @branch_ledger = dbo.lgt_fn_branch_ledger(@LoginBranchID);

    SET @booking_bp   = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');

    SET @to_pay       = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');

    SET @credit_mode  = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');

    SET @return_t     = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','RETURN_T');

    SET @rto_t        = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','RTO_T');

    SET @delivery_done= dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','DELIVERY_DONE');

    SET @cash_mode    = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');

    SET @doc_type     = dbo.rwf_fn_getAppListElmRowId('CHALLEN_TYPE','CASHINVOICE');

    SET @adhock       = dbo.lgt_fn_app_var_int('ADHOCK');

    SET @stop_cash_check=dbo.lgt_fn_app_var_int('LGT_IS_STOP_CHECK_POSTING_FROM_DS');



    IF dbo.lgt_fn_app_var_int('LGT_IS_GODOWNWISE_CASHLEDGER')=1

        SET @branch_ledger=dbo.lgt_fn_branch_ledger(@LoginGodownId);

    IF ISNULL(@branch_ledger,0)=0

        SET @branch_ledger=dbo.lgt_fn_branch_ledger(@LoginBranchID);



    /*----------------------------------------------------- the challans

      One row per challan in this settlement, amounts already aggregated.

    ------------------------------------------------------------------*/

    DECLARE @chal TABLE (

        challan_head int PRIMARY KEY, cgst decimal(19,4), sgst decimal(19,4),

        igst decimal(19,4), cs_amount decimal(19,4), tds decimal(19,4),

        deduction decimal(19,4), pay_mode int, bank_ledger int,

        trans_date date, trans_id varchar(150), received decimal(19,4));

    /* Every challan currently belonging to the settlement.  This list is
       deliberately wider than @chal: @chal excludes CREDIT/RETURN/RTO rows,
       while @all_chal is used to remove any posting created before an admin
       changed the payment mode or settlement state. */
    DECLARE @all_chal TABLE (challan_head int PRIMARY KEY);

    INSERT INTO @all_chal (challan_head)
    SELECT DISTINCT sd.challen2challen_head
    FROM dbo.TBL_SETTLEMENT_DETAIL sd
    WHERE sd.set_for2st_head = @settHead
      AND sd.challen2challen_head IS NOT NULL;



    IF @settlement_by=1 AND @stop_cash_check=1

        INSERT INTO @chal (challan_head,cgst,sgst,igst,cs_amount,tds,deduction,

                           pay_mode,bank_ledger,trans_date,trans_id,received)

        SELECT sd.challen2challen_head,

               CONVERT(decimal(19,4),SUM(ISNULL(sd.CGST,0))),

               CONVERT(decimal(19,4),SUM(ISNULL(sd.SGST,0))),

               CONVERT(decimal(19,4),SUM(ISNULL(sd.IGST,0))),

               CONVERT(decimal(19,4),SUM(ISNULL(sd.CSAMOUNT,0))),

               CONVERT(decimal(19,4),SUM(ISNULL(sd.TDS,0))),

               CONVERT(decimal(19,4),SUM(ISNULL(sd.Deduction,0))),

               MAX(ISNULL(sd.payment_status2app_elm,0)),MAX(ISNULL(sd.bank2Ledger,0)),

               MAX(sd.transaction_date),MAX(ISNULL(sd.transaction_id,'')),

               CONVERT(decimal(19,4),SUM(ISNULL(sd.Total_Received_Amount,0)))

        FROM dbo.TBL_SETTLEMENT_DETAIL sd

        LEFT JOIN dbo.TBL_LR_HEAD lr ON lr.row_id=sd.lr2lr_head

        WHERE sd.set_for2st_head=@settHead

          AND sd.challen2challen_head IS NOT NULL

          AND ((lr.lr_payment_type2app_elm=@to_pay AND sd.payment_status2app_elm=@cash_mode)

            OR (lr.lr_payment_type2app_elm<>@to_pay AND sd.payment_status2app_elm<>@credit_mode))

          AND ISNULL(sd.ops_status2app_elm,0) NOT IN (@return_t,@rto_t)

        GROUP BY sd.challen2challen_head;

    ELSE

        INSERT INTO @chal (challan_head, cgst, sgst, igst, cs_amount, tds, deduction,

                           pay_mode, bank_ledger, trans_date, trans_id, received)

        SELECT challen2challen_head,

           CONVERT(decimal(19,4), SUM(ISNULL(CGST,0))),

           CONVERT(decimal(19,4), SUM(ISNULL(SGST,0))),

           CONVERT(decimal(19,4), SUM(ISNULL(IGST,0))),

           CONVERT(decimal(19,4), SUM(ISNULL(CSAMOUNT,0))),

           CONVERT(decimal(19,4), SUM(ISNULL(TDS,0))),

           CONVERT(decimal(19,4), SUM(ISNULL(Deduction,0))),

           MAX(ISNULL(payment_status2app_elm,0)),

           MAX(ISNULL(bank2Ledger,0)),

           MAX(transaction_date),

           MAX(ISNULL(transaction_id,'')),

           CONVERT(decimal(19,4), SUM(ISNULL(Total_Received_Amount,0)))

    FROM   dbo.TBL_settlement_detail

    WHERE  set_for2st_head = @settHead

      AND  challen2challen_head IS NOT NULL

      AND  payment_status2app_elm <> @credit_mode

      AND  ISNULL(ops_status2app_elm,0) NOT IN (@return_t, @rto_t)

    GROUP BY challen2challen_head;



    DECLARE @own_tran bit = 0;

    IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @own_tran = 1; END



    BEGIN TRY

        /*------------------------------------------------ stale posting cleanup
          A CASH/BANK settlement can already have a legacy receipt voucher when
          an authorised user changes the detail payment mode to CREDIT.  CREDIT
          is correctly excluded from @chal, but exclusion alone does not remove
          the old posting.  Resolve both legacy and framework voucher identities
          and delete strictly child-first inside this transaction.
        ----------------------------------------------------------------------*/
        DECLARE @old_receipt TABLE (receipt_id int PRIMARY KEY);
        DECLARE @old_vmaster TABLE (vmaster_id int PRIMARY KEY);

        INSERT INTO @old_receipt (receipt_id)
        SELECT DISTINCT br.row_id
        FROM dbo.TBL_BILL_RECEIPTS br
        JOIN @all_chal ac ON ac.challan_head = br._f_row_id
        WHERE br._f_obj_id = 1001
          AND (br.reserv3=@settHead OR
               (br.reserv3 IS NULL AND NOT EXISTS
                    (SELECT 1 FROM dbo.TBL_SETTLEMENT_DETAIL xsd
                     JOIN dbo.TBL_SETTLEMENT_HEAD xsh ON xsh.row_id=xsd.set_for2st_head
                     WHERE xsd.challen2challen_head=ac.challan_head
                       AND xsh.row_id<>@settHead AND ISNULL(xsh.isFinal,0)=1)));

        INSERT INTO @old_vmaster (vmaster_id)
        SELECT DISTINCT vm.row_id
        FROM dbo.TBL_VMASTER vm
        WHERE vm._f_obj_id = @OBJ_ID
          AND
          (
              /* Current posting framework identity. */
              (vm._f_row_id = @settHead
               AND EXISTS
                   (SELECT 1
                    FROM @all_chal ac
                    WHERE ac.challan_head = vm.source_detail_id))

              /* Legacy identity: VMASTER._f_row_id stored receipt row_id. */
              OR EXISTS
                   (SELECT 1
                    FROM @old_receipt oldr
                    WHERE oldr.receipt_id = vm._f_row_id)

              /* Legacy orphan fallback when an earlier edit deleted only the
                 receipt but left its voucher behind. Settlement number is the
                 source document number and is unique for this workflow. */
              OR (vm.doc_num = @settlement_no
                  AND vm.vmaster2vouchertype = @vt_receipt)
          );

        EXEC sys.sp_set_session_context N'lgt_allow_sealed_edit', 1;

        DELETE ref
        FROM dbo.[TBL_REFERENCE ] ref
        WHERE ref.ref_vch_no2vmaster IN
              (SELECT oldvm.vmaster_id FROM @old_vmaster oldvm)
           OR EXISTS
              (
                  SELECT 1
                  FROM dbo.TBL_VOUCHER_DETAIL oldvd
                  JOIN @old_vmaster oldvm
                    ON oldvm.vmaster_id = oldvd.voucherdetail2vmaster
                  WHERE oldvd.row_id = ref.ref_vch_no2voucherdetail
              );

        DELETE oldvd
        FROM dbo.TBL_VOUCHER_DETAIL oldvd
        JOIN @old_vmaster oldvm
          ON oldvm.vmaster_id = oldvd.voucherdetail2vmaster;

        DELETE oldvmrow
        FROM dbo.TBL_VMASTER oldvmrow
        JOIN @old_vmaster oldvm
          ON oldvm.vmaster_id = oldvmrow.row_id;

        DELETE oldbcd
        FROM dbo.TBL_BILL_CHALLANS_DET oldbcd
        JOIN @old_receipt oldr
          ON oldr.receipt_id = oldbcd.bill_chal_det2bill_receipt;

        DELETE oldbr
        FROM dbo.TBL_BILL_RECEIPTS oldbr
        JOIN @old_receipt oldr
          ON oldr.receipt_id = oldbr.row_id;

        EXEC sys.sp_set_session_context N'lgt_allow_sealed_edit', 0;

        /* A non-final settlement must not retain a posting.  Cleanup above is
           still required, but there is nothing to recreate. */
        IF @is_final <> 1
        BEGIN
            IF @own_tran = 1 COMMIT TRANSACTION;
            RETURN 0;
        END;



        /* Operational settlement/challan status flow from the source SP. */

        IF @settlement_by=1

        BEGIN

            UPDATE cs

               SET cs.chal_status=NULL,

                   cs.receiptmode2AppElm=@credit_mode,

                   cs.isFinal=@is_final

            FROM dbo.TBL_CHALLEN_HEAD_SALES cs

            WHERE cs.row_id IN

                  (SELECT sd.challen2challen_head

                   FROM dbo.TBL_SETTLEMENT_DETAIL sd

                   WHERE sd.set_for2st_head=@settHead

                     AND sd.payment_status2app_elm=@credit_mode

                     AND sd.ops_status2app_elm=@delivery_done);



            --UPDATE lr

            --   SET lr.lr_ops_status2app_elm=sd.ops_status2app_elm

            --FROM dbo.TBL_SETTLEMENT_DETAIL sd

            --JOIN dbo.TBL_LR_HEAD lr ON lr.row_id=sd.lr2lr_head

            --WHERE sd.set_for2st_head=@settHead

            --  AND ISNULL(sd.ops_status2app_elm,0) IN (@return_t,@rto_t);



            DELETE FROM dbo.TBL_CHALLEN_DETAILS_SALES

            WHERE chal_for2chal_head IN

                  (SELECT challen2challen_head FROM dbo.TBL_SETTLEMENT_DETAIL

                   WHERE set_for2st_head=@settHead

                     AND ISNULL(ops_status2app_elm,0) IN (@return_t,@rto_t));

            DELETE FROM dbo.TBL_CHALLEN_CHARGES_SALES

            WHERE chal_for2chal_head IN

                  (SELECT challen2challen_head FROM dbo.TBL_SETTLEMENT_DETAIL

                   WHERE set_for2st_head=@settHead

                     AND ISNULL(ops_status2app_elm,0) IN (@return_t,@rto_t));

            DELETE FROM dbo.TBL_CHALLEN_HEAD_SALES

            WHERE row_id IN

                  (SELECT challen2challen_head FROM dbo.TBL_SETTLEMENT_DETAIL

                   WHERE set_for2st_head=@settHead

                     AND ISNULL(ops_status2app_elm,0) IN (@return_t,@rto_t));



            UPDATE dbo.TBL_SETTLEMENT_DETAIL

               SET challen2challen_head=NULL,payment_status2app_elm=NULL

            WHERE set_for2st_head=@settHead

              AND ISNULL(ops_status2app_elm,0) IN (@return_t,@rto_t);

        END

ELSE

            UPDATE cs

               SET cs.chal_status=NULL,

                   cs.receiptmode2AppElm=@credit_mode,

                   cs.isFinal=@is_final

            FROM dbo.TBL_CHALLEN_HEAD_SALES cs

            WHERE cs.row_id IN

                  (SELECT sd.challen2challen_head

                   FROM dbo.TBL_SETTLEMENT_DETAIL sd

                   WHERE sd.set_for2st_head=@settHead

                     AND sd.payment_status2app_elm=@credit_mode);



        IF @settlement_by=1 AND @stop_cash_check=1

            UPDATE cs

               SET 

			   cs.trans_no=sd.transaction_id,

			   cs.transaction_id=sd.transaction_id,

                   cs.transaction_date=sd.transaction_date,

                   cs.bank2Ledger=sd.bank2Ledger

            FROM dbo.TBL_SETTLEMENT_DETAIL sd

            LEFT JOIN dbo.TBL_LR_HEAD lr ON lr.row_id=sd.lr2lr_head

            JOIN dbo.TBL_CHALLEN_HEAD_SALES cs ON cs.row_id=sd.challen2challen_head

            WHERE sd.set_for2st_head=@settHead

              AND sd.challen2challen_head IS NOT NULL

              AND lr.lr_payment_type2app_elm=@to_pay

              AND sd.payment_status2app_elm NOT IN (@cash_mode,@credit_mode)

              AND ISNULL(sd.ops_status2app_elm,0) NOT IN (@return_t,@rto_t);



        DECLARE @challan int, @cgst decimal(19,4), @sgst decimal(19,4), @igst decimal(19,4),

                @cs_amount decimal(19,4), @tds decimal(19,4), @ded decimal(19,4),

                @pay_mode int, @bank_ledger int, @trans_date date, @trans_id varchar(150),

                @received decimal(19,4), @mop varchar(150), @receipt_id int,

                @bill_no varchar(150), @bank_name varchar(250), @gc_list varchar(max),

                @party_name varchar(150), @remarks varchar(max),

                @old_data int, @lr_pay_type int, @line int, @n int;



        SELECT TOP 1 @party_name = cust_name FROM dbo.TBL_BUS_CUST WHERE row_id = @party_id;



        DECLARE cur CURSOR LOCAL FAST_FORWARD FOR

            SELECT challan_head, cgst, sgst, igst, cs_amount, tds, deduction,

                   pay_mode, bank_ledger, trans_date, trans_id, received

            FROM @chal ORDER BY challan_head;



        OPEN cur;

        FETCH NEXT FROM cur INTO @challan, @cgst, @sgst, @igst, @cs_amount, @tds, @ded,

                                 @pay_mode, @bank_ledger, @trans_date, @trans_id, @received;



        WHILE @@FETCH_STATUS = 0

        BEGIN

            SELECT @mop = elm.elm_ref

            FROM   dbo.TBL_APP_LIST_ELM elm

            JOIN   dbo.TBL_APP_LIST e ON e.row_id = elm.list_elm2app_list

            WHERE  elm.row_id = @pay_mode AND e.list_ref = 'BILL_RECEIPT_TYPES';



            ---------------------------------------------- receipt header/detail

            DELETE FROM dbo.TBL_BILL_CHALLANS_DET

            WHERE bill_chal_det2bill_receipt IN

                  (SELECT row_id FROM dbo.TBL_BILL_RECEIPTS

                   WHERE _f_row_id=@challan AND _f_obj_id=1001 AND reserv3=@settHead);

            DELETE FROM dbo.TBL_BILL_RECEIPTS

            WHERE _f_row_id=@challan AND _f_obj_id=1001 AND reserv3=@settHead;



            SET @receipt_id = NEXT VALUE FOR dbo.seq_bill_receipts;

            EXEC dbo.lgt_sp_GetBillingRecieptNumber @LoginBranchID, @bill_no OUTPUT;

            SELECT TOP 1 @bank_name = sub_name FROM dbo.TBL_LEDGERS WHERE row_id = @bank_ledger;



            INSERT INTO dbo.TBL_BILL_RECEIPTS

                  (row_id, billdate, receipt_type, chq_dt, chq_no, chq_bank, bill_number,

                   receipt_type2app_elm, bill_for2bus_cust, bill_type2app_elm,

                   bill_createdfor2bus_acc, bill_createdfor2bus_dept, bill_createdby2user,

                   total_inv_rec_amt, chq_bank2ledgers, is_edit, bill_recfor2branch,

                   _f_row_id, _f_obj_id, chqamount, bill_remarks, reserv3)

            VALUES (@receipt_id, @entry_date, 'REC', @trans_date, @trans_id, @bank_name, @bill_no,

                   @pay_mode, @party_id, dbo.rwf_fn_getAppListElmRowId('BILL_TYPE','RECEIPT'),

                   @LoginAccountID, @LoginDeptID, @LoginUserID,

                   @received, @bank_ledger, 1, @LoginBranchID,

                   @challan, 1001, @received, @remark, @settHead);



            INSERT INTO dbo.TBL_BILL_CHALLANS_DET

                  (row_id,amount,bill_chal_det2bill_receipt,bill_chal2challan,

                   balance,tds,recd_amt,_f_row_id,_f_obj_id)

            VALUES(NEXT VALUE FOR dbo.seq_bill_challans_det,@received+@tds+@ded,@receipt_id,@challan,

                   dbo.lgt_fn_challan_lr_pending_amount(@challan,NULL,NULL),@tds,@received,@challan,1001);



            ------------------------------------------------------- the remark

            SET @gc_list = '';

            SELECT @gc_list = COALESCE(@gc_list + ', ', '') + lh.lr_id

            FROM   dbo.TBL_settlement_detail cds

            JOIN   dbo.TBL_LR_HEAD lh ON lh.row_id = cds.lr2lr_head

            WHERE  cds.challen2challen_head = @challan AND cds.set_for2st_head = @settHead;



            SET @remarks = 'Settlement Number: ' + ISNULL(@settlement_no,'') + '; '

                         + ISNULL(@party_name,'') + ' ; GC No: ' + ISNULL(@gc_list,'') + ';';



            /*=============================================== build the entry */

            DECLARE @lines dbo.LGT_VoucherLine;

            DELETE FROM @lines;

            SET @line = 0;



            -- DEBIT what was received

            IF @received>0

            BEGIN

                SET @line = @line + 1;

                INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)

                VALUES (@line,

                        CASE WHEN @mop = 'CASH' THEN @branch_ledger ELSE @bank_ledger END,

                        'DR', @received,

                        CASE WHEN @mop = 'CASH' THEN 'Received in cash' ELSE 'Received by bank' END);

            END



            IF @tds <> 0

            BEGIN

                SET @line = @line + 1;

                INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)

                VALUES (@line, dbo.lgt_fn_charge_expense_ledger('@TDS'), 'DR', @tds, 'TDS');

            END



            IF @ded <> 0

            BEGIN

                SET @line = @line + 1;

                INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)

                VALUES (@line, dbo.lgt_fn_charge_expense_ledger('@DED'), 'DR', @ded, 'Deduction');

            END



            -- CREDIT each GST component

            DECLARE @tax TABLE (amt decimal(19,4), code varchar(10));

            DELETE FROM @tax;

            INSERT INTO @tax VALUES (@cgst,'@CGS'), (@sgst,'@SGS'), (@igst,'@IGS');



            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)

            SELECT @line + ROW_NUMBER() OVER (ORDER BY t.code),

                   dbo.lgt_fn_charge_income_ledger(t.code), 'CR', t.amt, 'GST ' + t.code

            FROM   @tax t WHERE t.amt <> 0;



            SELECT @line = ISNULL(MAX(line_no), @line) FROM @lines;



            /*------------------------------------------------ charge credits

              TO_PAY credits the booking-side ledger; PAID credits each charge

              income ledger.  TOP 1 + ORDER BY added - the original read this

              from an unordered multi-row join.

            ----------------------------------------------------------------*/

            SELECT TOP 1 @lr_pay_type = lr.lr_payment_type2app_elm,

                         @old_data    = ISNULL(lr.lr_chrg2chrg_tmpl,0)

            FROM   dbo.tbl_lr_head lr

            JOIN   dbo.TBL_CHALLEN_DETAILS_SALES cd ON cd.chal_for2challr_head = lr.row_id

            WHERE  cd.chal_for2chal_head = @challan

            ORDER BY lr.row_id;



            IF @lr_pay_type = @to_pay

            BEGIN

                IF @old_data = 1

                    INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)

                    SELECT @line + ROW_NUMBER() OVER (ORDER BY ISNULL(b.debitledger,0)),

      ISNULL(b.debitledger,0), 'CR',

                           CONVERT(decimal(19,4), SUM(ISNULL(ccs.charges_amount,0))), 'Booking charges'

                    FROM   dbo.TBL_CHALLEN_CHARGES_SALES ccs

                    JOIN   dbo.TBL_CHALLEN_HEAD_SALES s ON s.row_id = ccs.chal_for2chal_head

                    JOIN   dbo.TBL_BRANCH_LINKING b ON b.branch_rowid = s.chal_createdby2branch

                    WHERE  ccs.chal_for2chal_head = @challan AND ccs.chal_chrg_bp2app_elm = @booking_bp

                    GROUP BY ISNULL(b.debitledger,0)

                    HAVING SUM(ISNULL(ccs.charges_amount,0)) > 0;

                ELSE

                BEGIN

                    IF NOT EXISTS (SELECT 1 FROM dbo.TBL_LEDGERS WHERE row_id = @adhock)

                        THROW 51003, 'Ledger not found in ledger master for the ADHOCK app variable.', 1;



                    INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)

                    SELECT @line + 1, @adhock, 'CR',

                           CONVERT(decimal(19,4), SUM(ISNULL(charges_amount,0))), 'Booking charges (adhock)'

                    FROM   dbo.TBL_CHALLEN_CHARGES_SALES

                    WHERE  chal_for2chal_head = @challan AND chal_chrg_bp2app_elm = @booking_bp

                    HAVING SUM(ISNULL(charges_amount,0)) > 0;

                END



                SELECT @line = ISNULL(MAX(line_no), @line) FROM @lines;



                INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)

                SELECT @line + ROW_NUMBER() OVER (ORDER BY crgh.chrg_income2ledger),

                       crgh.chrg_income2ledger, 'CR',

                       CONVERT(decimal(19,4), SUM(ISNULL(ccs.charges_amount,0))), 'Settlement charges'

                FROM   dbo.TBL_CHALLEN_CHARGES_SALES ccs

                JOIN   dbo.TBL_CHRG_HEAD crgh ON ccs.chal_charges2charg_head = crgh.row_id

                WHERE  ccs.chal_for2chal_head = @challan AND ccs.chal_chrg_bp2app_elm <> @booking_bp

                GROUP BY crgh.chrg_income2ledger

                HAVING SUM(ISNULL(ccs.charges_amount,0)) > 0;

            END

            ELSE

                INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)

                SELECT @line + ROW_NUMBER() OVER (ORDER BY crgh.chrg_income2ledger),

                       crgh.chrg_income2ledger, 'CR',

                       CONVERT(decimal(19,4), SUM(ISNULL(ccs.charges_amount,0))), 'Settlement charges'

                FROM   dbo.TBL_CHALLEN_CHARGES_SALES ccs

                JOIN   dbo.TBL_CHRG_HEAD crgh ON ccs.chal_charges2charg_head = crgh.row_id

                WHERE  ccs.chal_for2chal_head = @challan

                GROUP BY crgh.chrg_income2ledger

                HAVING SUM(ISNULL(ccs.charges_amount,0)) > 0;



            -- PARTIAL_SETTLEMENT_POSTING
            DECLARE @target_credit decimal(19,4), @source_credit decimal(19,4), @rounding_difference decimal(19,4);
            SELECT @target_credit=ISNULL(SUM(amount),0) FROM @lines WHERE dr_cr='DR';
            SELECT @source_credit=ISNULL(SUM(amount),0) FROM @lines WHERE dr_cr='CR';
            IF @target_credit>0 AND @source_credit<=0
                THROW 51120,'No credit ledger amount is available for partial settlement posting.',1;
            IF @source_credit>0
            BEGIN
                UPDATE @lines SET amount=ROUND(amount*@target_credit/@source_credit,2) WHERE dr_cr='CR';
                SELECT @rounding_difference=@target_credit-ISNULL(SUM(amount),0) FROM @lines WHERE dr_cr='CR';
                ;WITH last_credit AS
                (SELECT TOP 1 * FROM @lines WHERE dr_cr='CR' ORDER BY line_no DESC)
                UPDATE last_credit SET amount=amount+@rounding_difference;
            END

            IF EXISTS (SELECT 1 FROM @lines WHERE ISNULL(ledger_id,0) = 0)

                THROW 51004, 'A charge head or tax head is not mapped to a ledger.', 1;



            /*  Keyed on the CHALLAN, not the freshly generated receipt id, so a

                re-post replaces instead of duplicating.                       */

            DECLARE @series_id varchar(50);

            EXEC dbo.lgt_sp_GetSeriesNumber @LoginBranchID,@series_id OUTPUT;



            IF EXISTS (SELECT 1 FROM @lines)

            BEGIN

                EXEC dbo.lgt_sp_post_voucher @lines            = @lines,

                 @source_obj_id    = @OBJ_ID,

                 @source_row_id    = @settHead,

                 @voucher_type_id  = @vt_receipt,

                 @doc_num          = @settlement_no,

                 @posting_purpose  = 'SETTLEMENT',

                 @source_detail_id = @challan,

                 @branch_id        = @LoginBranchID,

                 @dept_id          = @LoginDeptID,

                 @bus_acc_id       = @LoginAccountID,

                 @user_id          = @LoginUserID,

                 @fin_year_id      = @finYearID,

                 @vch_date         = @entry_date,

                 @vch_doc_type_id  = @doc_type,

                 @remarks          = @remarks,

                 @chq_no           = @trans_id,

                 @chq_date         = @trans_date,

                 @series_id        = @series_id,

                 @on_existing      = 'AUTO',

                 @caller           = 'lgt_sp_account_posting_settlement_lr',

                 @vmaster_row_id   = @vmaster_id OUTPUT;

            END;



            UPDATE dbo.TBL_VMASTER SET APIEntry=0 WHERE row_id=@vmaster_id;



            FETCH NEXT FROM cur INTO @challan, @cgst, @sgst, @igst, @cs_amount, @tds, @ded,

                                     @pay_mode, @bank_ledger, @trans_date, @trans_id, @received;

        END



        CLOSE cur; DEALLOCATE cur;



        IF @own_tran = 1 COMMIT TRANSACTION;

    END TRY

    BEGIN CATCH

        IF CURSOR_STATUS('local','cur') >= 0 BEGIN CLOSE cur; DEALLOCATE cur; END

        IF @own_tran = 1 AND @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        EXEC sys.sp_set_session_context N'lgt_allow_sealed_edit', 0;

        THROW;

    END CATCH

END
