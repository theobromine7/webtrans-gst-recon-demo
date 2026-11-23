/*==============================================================================
  lgt_sp_account_posting_lhs_purchase

  CHANGE: own-vehicle purchase posting is now controlled by one app variable.

      LGT_DONT_STOP_OWNVEHICLE_POST = 1   own vehicle  -> purchase posting DONE
      LGT_DONT_STOP_OWNVEHICLE_POST = 0   own vehicle  -> purchase posting STOPPED
      (missing / not 1 is treated as 0, so the default is to stop)

  Non-owned vehicles always post, as before.

  "Purchase posting" = the FREIGHT voucher and the TRIP_ADD_EXP voucher.
  Munshiyana, Bilty, TDS and Advance vouchers are NOT affected by this rule.

  The old LGT_STOP_OWN_VEH_PURCHASE_POSTING variable is no longer used here: the
  previous version already overrode it with a hard stop for own vehicles.

  ADVANCE DUPLICATE-PREVENTION CHANGE
  ---------------------------------------------------------------------------
    * The canonical source_detail_id is tbl_lhs_advance.row_id.
    * Excluded advance rows are not posted.
    * When exactly one legacy ADVANCE voucher exists with NULL transaction type
      and source_detail_id 0, it is safely adopted to the canonical key before
      posting. This makes an edit update that voucher instead of inserting a
      duplicate.

  ACCOUNTING (unchanged)
  ---------------------------------------------------------------------------
    FREIGHT        Purchase   CR vendor  total booking charges  + NEW reference
                              DR one line per charge expense ledger
    MUNSHIYANA     Journal    DR vendor  @MUN total  + AGAINST reference
                              CR one line per @MUN expense ledger
    BILTY          Journal    DR vendor  @BILTY total + AGAINST reference
                              CR one line per @BILTY expense ledger
    TRIP_ADD_EXP   Purchase   CR vendor  additional expense + reference
                              DR the LGT_TRIP_ADDITIONAL_EXP ledger
    TDS            Journal    DR vendor  TDS + AGAINST reference
                              CR TDS ledger
    ADVANCE        Payment    DR vendor  advance + AGAINST reference,
                              parented to the freight reference
                              CR branch cash (CASH) or bank ledger
                              -- one voucher PER ADVANCE ROW

  Charge heads @ADV, @BAL, @MUN, @BILTY and @TDS are excluded from the freight
  total; each is posted by its own voucher.
==============================================================================*/
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO


/*------------------------------------------------------------------------
  PREFLIGHT - this procedure needs the framework.
------------------------------------------------------------------------*/
IF TYPE_ID('dbo.LGT_VoucherLine') IS NULL
   OR OBJECT_ID('dbo.lgt_sp_post_voucher') IS NULL
   OR OBJECT_ID('dbo.vw_lgt_constants')    IS NULL
BEGIN
    PRINT '';
    PRINT '*******************************************************************';
    PRINT '  NOT DEPLOYED - the posting framework is not installed in this';
    PRINT '  database.  Missing:';
    IF OBJECT_ID('dbo.vw_lgt_constants')    IS NULL PRINT '     05_posting_helpers.sql';
    IF OBJECT_ID('dbo.lgt_fn_is_period_locked') IS NULL PRINT '     07_edit_policy.sql';
    IF TYPE_ID('dbo.LGT_VoucherLine') IS NULL
       OR OBJECT_ID('dbo.lgt_sp_post_voucher') IS NULL PRINT '     08_posting_framework.sql';
    PRINT '';
    PRINT '  Run the 1_framework scripts 01 to 10 in order, then re-run this file.';
    PRINT '';
    PRINT '  The Msg 2715 / Msg 1087 errors that follow are EXPECTED and harmless -';
    PRINT '  SQL Server still compiles the batch even though it will not run it.';
    PRINT '  No procedure was created or altered.';
    PRINT '*******************************************************************';
    SET NOEXEC ON;
END
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_account_posting_lhs_purchase
(
    @nLhsHeadRowId      int,
    @lIsNewLhsEntry     bit,
    @nLoginBranchRowId  int,
    @sFinancialYear     varchar(4),
    @sLhsJsonEntity     varchar(max)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OBJ_ID int = 46;

    DECLARE @new_ref int, @against_ref int;
    SELECT  @new_ref = ref_new, @against_ref = ref_against FROM dbo.vw_lgt_constants;

    DECLARE @lhsno varchar(50), @chlndate datetime2, @vendor_id int, @vendor_ledger int,
            @branch_id int, @dept_id int, @bus_acc int, @user_id int, @fin_year int,
            @vehicle_no varchar(50), @frombr varchar(250), @tobranch varchar(250),
            @gdm_ids varchar(max), @remarks varchar(max),
            @vehicle_nature int, @own_vehicle int,
            @dont_stop_own int, @is_own_vehicle bit,
            @stop_advance int, @vt_purchase int, @vt_journal int, @vt_payment int,
            @doc_type int, @bp_booking int,
            @total_amount decimal(19,4), @mun decimal(19,4), @bilty decimal(19,4),
            @tds decimal(19,4), @tds_ledger int,
            @trip_add_exp decimal(19,4), @trip_add_ledger int,
            @post_purchase bit, @vmaster_id int, @parent_ref_id int = NULL,
            @line int, @challan_head_id int, @challan_no varchar(20),
            @collection_delivery decimal(19,4) = 0;

    ------------------------------------------------------------------ source
    SELECT @vehicle_nature = lhs_veh_owner_type2app_elm
    FROM   dbo.TBL_LHS_HEAD WHERE row_id = @nLhsHeadRowId;

    IF @@ROWCOUNT = 0 THROW 51001, 'LHS not found.', 1;

    -- column names taken verbatim from the original procedure
    SELECT TOP 1
           @lhsno      = lh.Lhs_no,
           @chlndate   = lh.create_dt,
           @branch_id  = lh.lhs_org_br2branch,
           @bus_acc    = lh.lhs_created2bus_acc,
           @dept_id    = lh.lhs_created2bus_dept,
           @user_id    = lh.lhs_create2user,
           @vehicle_no = lh.veh_no,
           @vendor_id  = lh.lhs_veh_vendor2bus_cust,
           @tds        = CONVERT(decimal(19,4), ISNULL(lh.tds_amount,0))
    FROM   dbo.TBL_LHS_HEAD lh WHERE lh.row_id = @nLhsHeadRowId;

    IF @chlndate IS NULL THROW 51002, 'LHS date is missing.', 1;

    SET @vendor_ledger = dbo.lgt_fn_party_ledger(@vendor_id);
    IF @vendor_ledger = 0
        THROW 51003, '[USER]Vendor is not linked to a ledger; save process aborted.', 1;

    SET @own_vehicle     = dbo.rwf_fn_getAppListElmRowId('VEHICLE_OWNER_TYPE','OWNED');
    SET @dont_stop_own   = dbo.lgt_fn_app_var_int('LGT_DONT_STOP_OWNVEHICLE_POST');
    SET @stop_advance    = dbo.lgt_fn_app_var_int('Lgt_Is_StopAdvancePosting');
    SET @bp_booking      = dbo.rwf_fn_getAppListElmRowId('LHS_BUSINESS_PROCESS','LHS_BOOKING');

    SET @vt_purchase = dbo.lgt_fn_voucher_type('Purchase');
    SET @vt_journal  = dbo.lgt_fn_voucher_type('Journal');
    SET @vt_payment  = dbo.lgt_fn_voucher_type('Payment');

    SELECT @doc_type = row_id FROM dbo.TBL_APP_LIST_ELM WHERE elm_ref = 'LHS';
    -- Framework resolves the actual TBL_FIN_YEAR.row_id from the LHS date.
    SET @fin_year = NULL;

    /*  The own-vehicle rule.
          not an own vehicle                          -> post purchase
          own vehicle and LGT_DONT_STOP_OWNVEHICLE_POST = 1 -> post purchase
          own vehicle and the variable is 0 / missing -> stop purchase posting
        This decides whether the whole freight voucher and the trip
        additional-expense voucher are posted.                              */
    SET @is_own_vehicle = CASE WHEN ISNULL(@vehicle_nature,0) = ISNULL(@own_vehicle,-1)
                               THEN 1 ELSE 0 END;

    SET @post_purchase = CASE WHEN @is_own_vehicle = 0               THEN 1
                              WHEN ISNULL(@dont_stop_own,0) = 1      THEN 1
                              ELSE 0 END;

    SELECT @frombr = b.branch_name
    FROM dbo.TBL_BRANCH b WHERE b.row_id = @branch_id;

    IF dbo.lgt_fn_app_var('JWF-LR-PAGE-TYPE') = 'FTL'
        SELECT @tobranch = c.city_name
        FROM dbo.TBL_LHS_HEAD h
        JOIN dbo.TBL_CITY c ON c.row_id = h.lhs_city2city
        WHERE h.row_id = @nLhsHeadRowId;
    ELSE
        SELECT @tobranch = b.branch_name
        FROM dbo.TBL_LHS_HEAD h
        JOIN dbo.TBL_BRANCH b ON b.row_id = h.lhs_final_br2branch
        WHERE h.row_id = @nLhsHeadRowId;

    SELECT @gdm_ids = STRING_AGG(CONVERT(varchar(max),g.gdm_id), ', ')
    FROM dbo.TBL_LHS_DET d
    JOIN dbo.TBL_GDM_HEAD g ON g.row_id = d.lhs_gdm2gdm_head
    WHERE d.lhs_det2lhs_head = @nLhsHeadRowId;

    SET @remarks = ' LHS NO.- ' + ISNULL(@lhsno,'') + ' VEH NO.- ' + ISNULL(@vehicle_no,'')
                 + ' , FROM ' + ISNULL(@frombr,'') + '   TO  ' + ISNULL(@tobranch,'')
                 + ' GDM NO: ' + ISNULL(@gdm_ids,'');

    /*------------------------------------------------- booking charge lines
      Everything except @ADV, @BAL, @MUN, @BILTY and @TDS - each of those gets
      its own voucher below.
    ------------------------------------------------------------------------*/
    DECLARE @charges TABLE (ledger_id int, amt decimal(19,4));
    INSERT INTO @charges (ledger_id, amt)
    SELECT ISNULL(c.chrg_expenses2ledger,0),
           CONVERT(decimal(19,4), SUM(ISNULL(l.amount,0)))
    FROM   dbo.TBL_LHS_CHARGES l          -- no NOLOCK: this is the money
    JOIN   dbo.tbl_chrg_head c ON c.row_id = l.lhs_chrg_hd2chrg_hd
    WHERE  l.lhs_chrg_det2lhs_head = @nLhsHeadRowId
      AND  l.lhs_chrg_bp2app_elm = @bp_booking
      AND  l.lhs_chrg_hd2chrg_hd NOT IN
           (SELECT ROW_ID FROM dbo.TBL_CHRG_HEAD
            WHERE chrg_code IN ('@ADV','@BAL','@MUN','@BILTY','@TDS'))
    GROUP BY ISNULL(c.chrg_expenses2ledger,0);

    IF EXISTS (SELECT 1 FROM @charges WHERE ledger_id = 0)
    BEGIN
        DECLARE @unlinked varchar(200) =
            (SELECT TOP 1 c.title FROM dbo.TBL_LHS_CHARGES l
             JOIN dbo.tbl_chrg_head c ON c.row_id = l.lhs_chrg_hd2chrg_hd
             WHERE l.lhs_chrg_det2lhs_head = @nLhsHeadRowId
               AND ISNULL(c.chrg_expenses2ledger,0) = 0);
        DECLARE @m1 varchar(400) = '[USER]Charge head ' + ISNULL(@unlinked,'')
                                 + ' is not linked with a ledger; save process aborted.';
        THROW 51004, @m1, 1;
    END

    /*  The ledger a charge head points at must exist in THIS database.  row_id
        values are per database (lgt_sp_CreateRowID = 2^28 * site + offset), so a
        charge-head master copied in from another client's database carries ledger
        ids that mean nothing here.  The framework refuses such a line anyway, but
        it can only name the ledger id - 'line 2 points at ledger 268435491'.  This
        names the charge head instead, which is the thing the user can go and fix.

        Only charges that actually post are checked: a zero amount produces no
        voucher line, so a head left unmapped but unused must not block the save.  */
    IF EXISTS (SELECT 1 FROM @charges
               WHERE amt <> 0 AND dbo.lgt_fn_ledger_exists(ledger_id) = 0)
    BEGIN
        DECLARE @dangling varchar(300) =
            (SELECT STRING_AGG(CONVERT(varchar(max), c.title), ', ')
             FROM   (SELECT DISTINCT ledger_id FROM @charges
                     WHERE amt <> 0 AND dbo.lgt_fn_ledger_exists(ledger_id) = 0) b
             JOIN   dbo.TBL_CHRG_HEAD c ON c.chrg_expenses2ledger = b.ledger_id);
        /* One head or several - say it so it reads properly either way. */
        DECLARE @lMany bit = CASE WHEN @dangling LIKE '%,%' THEN 1 ELSE 0 END;
        DECLARE @m3 varchar(500) =
              '[USER]' + CASE WHEN @lMany = 1 THEN 'These charge heads point at expense ledgers that do not exist: '
                              ELSE 'This charge head points at an expense ledger that does not exist: ' END
            + ISNULL(@dangling,'')
            + CASE WHEN @lMany = 1 THEN '. Set them in Master > Charge Head and save again.'
                   ELSE '. Set it in Master > Charge Head and save again.' END;
        THROW 51012, @m3, 1;
    END

    SELECT @total_amount = ISNULL(SUM(amt),0) FROM @charges;

    -- the other charge buckets
    SELECT @mun = CONVERT(decimal(19,4), ISNULL(SUM(ISNULL(lc.amount,0)),0))
    FROM   dbo.tbl_lhs_charges lc JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id = lc.lhs_chrg_hd2chrg_hd
    WHERE  lc.lhs_chrg_det2lhs_head = @nLhsHeadRowId AND ch.chrg_code = '@MUN';

    SELECT @bilty = CONVERT(decimal(19,4), ISNULL(SUM(ISNULL(lc.amount,0)),0))
    FROM   dbo.tbl_lhs_charges lc JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id = lc.lhs_chrg_hd2chrg_hd
    WHERE  lc.lhs_chrg_det2lhs_head = @nLhsHeadRowId AND ch.chrg_code = '@BILTY';

    SELECT @trip_add_exp = CONVERT(decimal(19,4), ISNULL(SUM(ISNULL(ae.amount,0)),0))
    FROM   dbo.TBL_LHS_ADDITIONAL_EXP ae WHERE ae.lhs_addexp2lhs_head = @nLhsHeadRowId;

    DECLARE @own_tran bit = 0;
    IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @own_tran = 1; END

    BEGIN TRY

        /*====================== operational challan flow ===================*/
        IF @lIsNewLhsEntry = 1
        BEGIN
            EXEC dbo.lgt_sp_GetChallenHeadNumber @nLoginBranchRowId, @challan_no OUTPUT;

            DECLARE @tmp_id bigint;
            EXEC dbo.lgt_sp_CreateRowID 1, 122, @tmp_id OUTPUT;
            SET @challan_head_id = CONVERT(int,@tmp_id);

            INSERT INTO dbo.TBL_CHALLEN_HEAD
                  (row_id, challen_id, create_dt, total_amount, chal_note,
                   chal_createdby2branch, chal_createdfor2bus_acc,
                   chal_createdfor2bus_dept, chal_createdby2user,
                   chal_type2app_elm, chal_for2bus_cust, chal_doc_type2app_elm,
                   chal_sale_sub_type, inv_tot_amt, vehicle_no, inv_type2app_elm,
                   is_edit, _f_row_id, _f_obj_id)
            VALUES(@challan_head_id, @challan_no, @chlndate, @total_amount, 'LHS_Challan',
                   @branch_id, @bus_acc, @dept_id, @user_id,
                   268435627, @vendor_id, 268435627,
                   'PR', @total_amount, @vehicle_no, 268435647,
                   0, @nLhsHeadRowId, @OBJ_ID);

            EXEC dbo.lgt_sp_CreateRowID 1, 124, @tmp_id OUTPUT;
            INSERT INTO dbo.TBL_CHALLEN_DOCUMENTS
                  (row_id, document_id, document_fld, chal_docs2chal_head,
                   _f_row_id, _f_obj_id)
            VALUES(CONVERT(int,@tmp_id), @lhsno, @nLhsHeadRowId, @challan_head_id,
                   @nLhsHeadRowId, @OBJ_ID);

            DECLARE @challan_details TABLE
            (
                seq int PRIMARY KEY,
                charge_amount decimal(19,4),
                charge_head_id int
            );

            INSERT INTO @challan_details(seq,charge_amount,charge_head_id)
            SELECT ROW_NUMBER() OVER (ORDER BY l.row_id),
                   CONVERT(decimal(19,4),ISNULL(l.amount,0)),
                   l.lhs_chrg_hd2chrg_hd
            FROM dbo.TBL_LHS_CHARGES l
            WHERE l.lhs_chrg_det2lhs_head = @nLhsHeadRowId
              AND l.lhs_chrg_bp2app_elm = @bp_booking
              AND l.lhs_chrg_hd2chrg_hd NOT IN
                  (SELECT row_id FROM dbo.TBL_CHRG_HEAD
                   WHERE chrg_code IN ('@ADV','@BAL','@MUN','@BILTY','@TDS'));

            DECLARE @challan_detail_count int = (SELECT COUNT(*) FROM @challan_details),
                    @challan_detail_seq int = 1;
            WHILE @challan_detail_seq <= @challan_detail_count
            BEGIN
                DECLARE @detail_amount decimal(19,4), @detail_charge int;
                SELECT @detail_amount=charge_amount,@detail_charge=charge_head_id
                FROM @challan_details WHERE seq=@challan_detail_seq;

                EXEC dbo.lgt_sp_CreateRowID 1, 123, @tmp_id OUTPUT;
                INSERT INTO dbo.TBL_CHALLEN_DETAILS
                      (row_id, charges_amount, chal_charges2charg_head,
                       chal_for2chal_head, chal_chrg_bp2app_elm, document_id, createdate)
                VALUES(CONVERT(int,@tmp_id), @detail_amount, @detail_charge,
                       @challan_head_id, 268435635, @nLhsHeadRowId, SYSDATETIME());
                SET @challan_detail_seq += 1;
            END

            UPDATE g
               SET g.gdm_status2app_elm = 268435489,
                   g.gdm_state2app_elm  = 268435486
            FROM dbo.TBL_GDM_HEAD g
            WHERE EXISTS
                  (SELECT 1 FROM dbo.TBL_LHS_DET d
                   WHERE d.lhs_det2lhs_head=@nLhsHeadRowId
                     AND d.lhs_gdm2gdm_head=g.row_id);
        END
        ELSE
        BEGIN
            SELECT TOP 1 @challan_head_id = lhs_chrg2challan_head
            FROM dbo.TBL_LHS_CHARGES
            WHERE lhs_chrg_det2lhs_head=@nLhsHeadRowId
              AND lhs_chrg_bp2app_elm=@bp_booking
              AND ISNULL(lhs_chrg2challan_head,0)>0;

            IF ISNULL(@challan_head_id,0)=0
                SELECT TOP 1 @challan_head_id=row_id
                FROM dbo.TBL_CHALLEN_HEAD
                WHERE _f_row_id=@nLhsHeadRowId AND _f_obj_id=@OBJ_ID;

            IF ISNULL(@challan_head_id,0)>0
                UPDATE dbo.TBL_CHALLEN_HEAD
                   SET total_amount=@total_amount, inv_tot_amt=@total_amount
                 WHERE row_id=@challan_head_id;
        END

        IF ISNULL(@challan_head_id,0)>0
            UPDATE dbo.TBL_LHS_CHARGES
               SET lhs_chrg2challan_head=@challan_head_id
             WHERE lhs_chrg_det2lhs_head=@nLhsHeadRowId
               AND lhs_chrg_bp2app_elm=@bp_booking;

        DECLARE @lines dbo.LGT_VoucherLine;

        /*================================ 1. FREIGHT  (Purchase) ==========
          Credit and debit built TOGETHER.
          Posted when @post_purchase = 1 (see the own-vehicle rule above).
        ==================================================================*/
        IF @post_purchase = 1
           AND @total_amount <> 0
        BEGIN
            DELETE FROM @lines;

            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration,
                                reference_id, reference_date, reference_type, party_id, ref_from_doc)
            VALUES (1, @vendor_ledger, 'CR', @total_amount, 'LHS freight - vendor',
                    @lhsno, @chlndate, @new_ref, @vendor_id, 'LHS');

            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            SELECT 1 + ROW_NUMBER() OVER (ORDER BY ledger_id), ledger_id, 'DR', amt, 'LHS freight charge'
            FROM   @charges WHERE amt <> 0;

            IF EXISTS (SELECT 1 FROM @lines)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher @lines = @lines, @source_obj_id = @OBJ_ID, @source_row_id = @nLhsHeadRowId,
                 @voucher_type_id = @vt_purchase, @doc_num = @lhsno,
                 @posting_purpose = 'FREIGHT', @source_detail_id = 0,
                 @branch_id = @branch_id, @dept_id = @dept_id, @bus_acc_id = @bus_acc,
                 @user_id = @user_id, @fin_year_id = @fin_year, @vch_date = @chlndate,
                 @vch_doc_type_id = @doc_type, @remarks = @remarks,
                 @on_existing = 'AUTO', @caller = 'lgt_sp_account_posting_lhs_purchase',
                 @vmaster_row_id = @vmaster_id OUTPUT;
            END;

            -- the freight reference becomes the parent for each advance
            SELECT TOP 1 @parent_ref_id = r.row_id
            FROM   dbo.[TBL_REFERENCE ] r
            JOIN   dbo.TBL_VOUCHER_DETAIL d ON d.row_id = r.ref_vch_no2voucherdetail
            WHERE  d.voucherdetail2vmaster = @vmaster_id AND r.ref_type2app_elm = @new_ref
            ORDER BY r.row_id;
        END

        /*================================ 2. MUNSHIYANA  (Journal) ========*/
        IF @mun <> 0
        BEGIN
            DELETE FROM @lines;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration,
                                reference_id, reference_date, reference_type, party_id, ref_from_doc)
            VALUES (1, @vendor_ledger, 'DR', @mun, 'Munshiyana',
                    @lhsno, @chlndate, @against_ref, @vendor_id, 'LHS');

            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            SELECT 1 + ROW_NUMBER() OVER (ORDER BY ch.chrg_expenses2ledger),
                   ch.chrg_expenses2ledger, 'CR',
                   CONVERT(decimal(19,4), SUM(ISNULL(lc.amount,0))), 'Munshiyana'
            FROM   dbo.tbl_lhs_charges lc
            JOIN   dbo.TBL_CHRG_HEAD ch ON ch.row_id = lc.lhs_chrg_hd2chrg_hd
            WHERE  lc.lhs_chrg_det2lhs_head = @nLhsHeadRowId AND ch.chrg_code = '@MUN'
            GROUP BY ch.chrg_expenses2ledger HAVING SUM(ISNULL(lc.amount,0)) > 0;

            IF EXISTS (SELECT 1 FROM @lines WHERE ISNULL(ledger_id,0) = 0)
                THROW 51005, '[USER]Munshiyana charge head is not linked to a ledger.', 1;

            /*  Same reasoning as the freight block: the ledger has to exist in THIS
                database, and naming the charge head beats naming a row id.  Every
                line here posts - the HAVING above already dropped the zero amounts -
                so all are checked except line 1, the vendor ledger, which was
                validated when @vendor_ledger was resolved.  */
            IF EXISTS (SELECT 1 FROM @lines
                       WHERE line_no > 1 AND dbo.lgt_fn_ledger_exists(ledger_id) = 0)
            BEGIN
                DECLARE @mun_head varchar(200) =
                    (SELECT TOP 1 title FROM dbo.TBL_CHRG_HEAD WHERE chrg_code = '@MUN');
                DECLARE @m4 varchar(500) = '[USER]Charge head ' + ISNULL(@mun_head,'MUNSHIYANA')
                                         + ' points at an expense ledger that does not exist; '
                                         + 'set it in Master > Charge Head. Save process aborted.';
                THROW 51013, @m4, 1;
            END

            DECLARE @rm varchar(max) = ' LHS NO.- ' + ISNULL(@lhsno,'') + 'MUNSHIYANA PAID.-' + @remarks;
            IF EXISTS (SELECT 1 FROM @lines)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher @lines = @lines, @source_obj_id = @OBJ_ID, @source_row_id = @nLhsHeadRowId,
                 @voucher_type_id = @vt_journal, @doc_num = @lhsno,
                 @posting_purpose = 'MUNSHIYANA', @source_detail_id = 0,
                 @branch_id = @branch_id, @dept_id = @dept_id, @bus_acc_id = @bus_acc,
                 @user_id = @user_id, @fin_year_id = @fin_year, @vch_date = @chlndate,
                 @vch_doc_type_id = @doc_type, @remarks = @rm,
                 @on_existing = 'AUTO', @caller = 'lgt_sp_account_posting_lhs_purchase',
                 @vmaster_row_id = @vmaster_id OUTPUT;
            END;
        END

        /*================================ 3. BILTY  (Journal) =============*/
        IF @bilty <> 0
        BEGIN
            DELETE FROM @lines;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration,
                                reference_id, reference_date, reference_type, party_id, ref_from_doc)
            VALUES (1, @vendor_ledger, 'DR', @bilty, 'Bilty',
                    @lhsno, @chlndate, @against_ref, @vendor_id, 'LHS');

            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            SELECT 1 + ROW_NUMBER() OVER (ORDER BY ch.chrg_expenses2ledger),
                   ch.chrg_expenses2ledger, 'CR',
                   CONVERT(decimal(19,4), SUM(ISNULL(lc.amount,0))), 'Bilty'
            FROM   dbo.tbl_lhs_charges lc
            JOIN   dbo.TBL_CHRG_HEAD ch ON ch.row_id = lc.lhs_chrg_hd2chrg_hd
            WHERE  lc.lhs_chrg_det2lhs_head = @nLhsHeadRowId AND ch.chrg_code = '@BILTY'
            GROUP BY ch.chrg_expenses2ledger HAVING SUM(ISNULL(lc.amount,0)) > 0;

            IF EXISTS (SELECT 1 FROM @lines WHERE ISNULL(ledger_id,0) = 0)
                THROW 51006, '[USER]Bilty charge head is not linked to a ledger.', 1;

            /*  As in the munshiyana block above.  */
            IF EXISTS (SELECT 1 FROM @lines
                       WHERE line_no > 1 AND dbo.lgt_fn_ledger_exists(ledger_id) = 0)
            BEGIN
                DECLARE @bilty_head varchar(200) =
                    (SELECT TOP 1 title FROM dbo.TBL_CHRG_HEAD WHERE chrg_code = '@BILTY');
                DECLARE @m5 varchar(500) = '[USER]Charge head ' + ISNULL(@bilty_head,'BILTY')
                                         + ' points at an expense ledger that does not exist; '
                                         + 'set it in Master > Charge Head. Save process aborted.';
                THROW 51014, @m5, 1;
            END

            IF EXISTS (SELECT 1 FROM @lines)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher @lines = @lines, @source_obj_id = @OBJ_ID, @source_row_id = @nLhsHeadRowId,
                 @voucher_type_id = @vt_journal, @doc_num = @lhsno,
                 @posting_purpose = 'BILTY', @source_detail_id = 0,
                 @branch_id = @branch_id, @dept_id = @dept_id, @bus_acc_id = @bus_acc,
                 @user_id = @user_id, @fin_year_id = @fin_year, @vch_date = @chlndate,
                 @vch_doc_type_id = @doc_type, @remarks = @remarks,
                 @on_existing = 'AUTO', @caller = 'lgt_sp_account_posting_lhs_purchase',
                 @vmaster_row_id = @vmaster_id OUTPUT;
            END;
        END

        /*=========================== 4. TRIP ADDITIONAL EXPENSE (Purchase) =
          Same own-vehicle rule as the freight voucher (@post_purchase).
        ==================================================================*/
        IF @trip_add_exp <> 0
           AND @post_purchase = 1
        BEGIN
            SET @trip_add_ledger = dbo.lgt_fn_app_var_int('LGT_TRIP_ADDITIONAL_EXP_LEDGER');
            IF @trip_add_ledger = 0
                THROW 51007, '[USER]Ledger not available for Additional Charges Expense; save process aborted.', 1;

            DELETE FROM @lines;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration,
                                reference_id, reference_date, reference_type, party_id, ref_from_doc)
            VALUES (1, @trip_add_ledger, 'DR', @trip_add_exp, 'Trip additional expense',
                    @lhsno, @chlndate, @new_ref, @vendor_id, 'LHS');

            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            SELECT 1 + ROW_NUMBER() OVER (ORDER BY ch.chrg_expenses2ledger),
                   ch.chrg_expenses2ledger, 'CR',
                   CONVERT(decimal(19,4),SUM(ISNULL(ae.amount,0))),
                   'Trip additional expense charge'
            FROM dbo.TBL_LHS_ADDITIONAL_EXP ae
            JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id=ae.exp2chrghead
            WHERE ae.lhs_addexp2lhs_head=@nLhsHeadRowId
              AND ISNULL(ae.amount,0)>0
            GROUP BY ch.chrg_expenses2ledger;

            IF EXISTS (SELECT 1 FROM @lines WHERE ISNULL(ledger_id,0)=0
                       OR dbo.lgt_fn_ledger_exists(ledger_id)=0)
                THROW 51010, '[USER]Ledger not available for an additional-expense charge head.', 1;

            IF EXISTS (SELECT 1 FROM @lines)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher @lines = @lines, @source_obj_id = @OBJ_ID, @source_row_id = @nLhsHeadRowId,
                 @voucher_type_id = @vt_purchase, @doc_num = @lhsno,
                 @posting_purpose = 'TRIP_ADD_EXP', @source_detail_id = 0,
                 @branch_id = @branch_id, @dept_id = @dept_id, @bus_acc_id = @bus_acc,
                 @user_id = @user_id, @fin_year_id = @fin_year, @vch_date = @chlndate,
                 @vch_doc_type_id = @doc_type, @remarks = @remarks,
                 @on_existing = 'AUTO', @caller = 'lgt_sp_account_posting_lhs_purchase',
                 @vmaster_row_id = @vmaster_id OUTPUT;
            END;
        END

        /*================================ 5. TDS  (Journal) ===============*/
        IF @tds <> 0
        BEGIN
            SELECT TOP 1 @tds_ledger = ISNULL(tm.tds_nature2ledger,0)
            FROM   dbo.TBL_BUS_CUST bc
            JOIN   dbo.TBL_TDS_MASTER td ON td.row_id = bc.tds2tds_mastr
            JOIN   dbo.TBL_TDS_NATURE tm ON tm.row_id = td.tds_master2tds_nature
            WHERE  bc.row_id = @vendor_id;

            IF ISNULL(@tds_ledger,0) = 0
                SET @tds_ledger = dbo.lgt_fn_charge_expense_ledger('@TDS');
            IF dbo.lgt_fn_ledger_exists(@tds_ledger) = 0
                THROW 51008, '[USER]Ledger not available for TDS.', 1;

            DELETE FROM @lines;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration,
                                reference_id, reference_date, reference_type, party_id, ref_from_doc)
            VALUES (1, @vendor_ledger, 'DR', @tds, 'TDS',
                    @lhsno, @chlndate, @against_ref, @vendor_id, 'LHS'),
                   (2, @tds_ledger,    'CR', @tds, 'TDS', NULL, NULL, NULL, NULL, NULL);

            DECLARE @rt varchar(max) = ' LHS NO.- ' + ISNULL(@lhsno,'') + ' TDS ENTRY- ' + @remarks;
            IF EXISTS (SELECT 1 FROM @lines)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher @lines = @lines, @source_obj_id = @OBJ_ID, @source_row_id = @nLhsHeadRowId,
                 @voucher_type_id = @vt_journal, @doc_num = @lhsno,
                 @posting_purpose = 'TDS', @source_detail_id = 0,
                 @branch_id = @branch_id, @dept_id = @dept_id, @bus_acc_id = @bus_acc,
                 @user_id = @user_id, @fin_year_id = @fin_year, @vch_date = @chlndate,
                 @vch_doc_type_id = @doc_type, @remarks = @rt,
                 @on_existing = 'AUTO', @caller = 'lgt_sp_account_posting_lhs_purchase',
                 @vmaster_row_id = @vmaster_id OUTPUT;
            END;
        END

        /*========================= 6. ADVANCE  (Payment, one per row) =====
          Keyed on tbl_lhs_advance.row_id - the ACTUAL id, not a positional
          row number.
        ==================================================================*/
        IF @stop_advance <> 1
        BEGIN
            DECLARE @adv_id int, @adv_amt decimal(19,4), @adv_paymode varchar(50),
                    @adv_bank int, @adv_branch int, @credit_ledger int,
                    @adv_pay_date datetime2, @adv_cheque_no varchar(200),
                    @adv_cheque_date datetime2, @adv_paymode_id int,
                    @trip_applicable int, @trip_ledger int, @advance_debit_ledger int;

            SELECT @collection_delivery=CONVERT(decimal(19,4),ISNULL(SUM(ISNULL(l.amount,0)),0))
            FROM dbo.TBL_LHS_CHARGES l
            JOIN dbo.TBL_CHRG_HEAD c ON c.row_id=l.lhs_chrg_hd2chrg_hd
            WHERE l.lhs_chrg_det2lhs_head=@nLhsHeadRowId
              AND l.lhs_chrg_bp2app_elm=@bp_booking
              AND c.chrg_code IN ('@DED','@DEC');

            DECLARE @cash_paymode int=dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');
            DECLARE @advance TABLE
            (
                seq int PRIMARY KEY,
                adv_id int NOT NULL,
                amount decimal(19,4) NOT NULL,
                paymode_id int,
                paymode varchar(50),
                pay_date datetime2,
                branch_id int,
                cheque_no varchar(200),
                cheque_date datetime2,
                bank_ledger int
            );

            INSERT INTO @advance
                  (seq,adv_id,amount,paymode_id,paymode,pay_date,branch_id,
                   cheque_no,cheque_date,bank_ledger)
            SELECT ROW_NUMBER() OVER (ORDER BY la.row_id),la.row_id,
                   CONVERT(decimal(19,4),ISNULL(la.amount,0)),
                   la.pay_mode2app_list_elm,UPPER(ISNULL(pm.elm_ref,pm.name)),
                   la.pay_date,ISNULL(la.payable_at2branch,@branch_id),
                   la.cheque_or_trans_id,la.cheque_or_trans_date,
                   ISNULL(la.bank_name2ledger,0)
            FROM dbo.tbl_lhs_advance la
            LEFT JOIN dbo.TBL_APP_LIST_ELM pm ON pm.row_id=la.pay_mode2app_list_elm
            WHERE la.lhs_advance2lhs_head=@nLhsHeadRowId
              AND ISNULL(la.isexcluded,0)<>1
              AND ISNULL(la.amount,0)<>0;

            DECLARE @first_cash_seq int=
                (SELECT TOP 1 seq FROM @advance WHERE paymode_id=@cash_paymode ORDER BY seq);

            IF @first_cash_seq IS NOT NULL
                UPDATE @advance SET amount=amount+@collection_delivery WHERE seq=@first_cash_seq;
            ELSE IF @collection_delivery>0
                INSERT INTO @advance
                      (seq,adv_id,amount,paymode_id,paymode,pay_date,branch_id,
                       cheque_no,cheque_date,bank_ledger)
                VALUES(ISNULL((SELECT MAX(seq) FROM @advance),0)+1,0,@collection_delivery,
                       @cash_paymode,'CASH',@chlndate,@branch_id,'',NULL,0);

            DELETE FROM dbo.TBL_BILL_CHALLANS_DET
            WHERE bill_chal_det2bill_receipt IN
                  (SELECT row_id FROM dbo.TBL_BILL_RECEIPTS
                   WHERE _f_obj_id=@OBJ_ID AND _f_row_id=@nLhsHeadRowId);
            DELETE FROM dbo.TBL_BILL_RECEIPTS
            WHERE _f_obj_id=@OBJ_ID AND _f_row_id=@nLhsHeadRowId;

            DECLARE adv CURSOR LOCAL FAST_FORWARD FOR
                SELECT adv_id,amount,paymode,bank_ledger,branch_id,pay_date,
                       cheque_no,cheque_date,paymode_id
                FROM @advance ORDER BY seq;

            OPEN adv;
            FETCH NEXT FROM adv INTO @adv_id,@adv_amt,@adv_paymode,@adv_bank,@adv_branch,
                                     @adv_pay_date,@adv_cheque_no,@adv_cheque_date,@adv_paymode_id;

            WHILE @@FETCH_STATUS = 0
            BEGIN
                SET @credit_ledger = CASE WHEN @adv_paymode = 'CASH'
                                          THEN dbo.lgt_fn_branch_ledger(@adv_branch)
                                          ELSE @adv_bank END;

                IF dbo.lgt_fn_ledger_exists(@credit_ledger) = 0
                    THROW 51009, '[USER]Branch or bank ledger for the LHS advance is not linked.', 1;

                SET @advance_debit_ledger=@vendor_ledger;
                SET @trip_applicable=dbo.lgt_fn_app_var_int('LGT_IS_TRIP_APPLICABLE');
                IF @vehicle_nature=@own_vehicle AND @trip_applicable=1
                BEGIN
                    SET @trip_ledger=dbo.lgt_fn_app_var_int('LGT_IS_TRIP_APPLICABLE_LEDGER');
                    IF dbo.lgt_fn_ledger_exists(@trip_ledger)=0
                        THROW 51011, '[USER]The ledger for trip advances is not set up (app variable LGT_IS_TRIP_APPLICABLE_LEDGER). Please ask your accounts team to configure it.', 1;
                    SET @advance_debit_ledger=@trip_ledger;
                END

                DELETE FROM @lines;
                INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration,
                                    reference_id, reference_date, reference_type, party_id,
                                    ref_from_doc, parent_ref_id)
                VALUES (1, @advance_debit_ledger, 'DR', @adv_amt, 'LHS advance - vendor',
                        @lhsno, @chlndate, @against_ref, @vendor_id, 'LHS', @parent_ref_id),
                       (2, @credit_ledger,  'CR', @adv_amt, 'LHS advance paid',
                        NULL, NULL, NULL, NULL, NULL, NULL);

                DECLARE @ra varchar(max) = ' LHS NO.- ' + ISNULL(@lhsno,'')
                                         + '  ADVANCE PAID TO VEH NO.- ' + ISNULL(@vehicle_no,'');
                DECLARE @advance_vch_date datetime2=ISNULL(@adv_pay_date,@chlndate);

                /* Resolve the stable ADVANCE purpose used by lgt_sp_post_voucher. */
                DECLARE @advance_purpose_id int =
                (
                    SELECT e.row_id
                    FROM dbo.TBL_APP_LIST_ELM e
                    JOIN dbo.TBL_APP_LIST l ON l.row_id=e.list_elm2app_list
                    WHERE l.list_ref='TRANS_ADV_TYPE'
                      AND e.elm_ref='ADVANCE'
                );

                IF @advance_purpose_id IS NULL
                    THROW 51015, '[USER]TRANS_ADV_TYPE/ADVANCE is not configured.', 1;

                /*
                  Legacy adoption is intentionally narrow:
                    - a real advance child row is being posted;
                    - the LHS has exactly one active, non-zero advance;
                    - no voucher already has the canonical ADVANCE/advance-row key;
                    - exactly one pre-framework Payment voucher exists with
                      Trans_type2app_list NULL and source_detail_id 0.

                  Under only those conditions the old header is assigned the
                  canonical key, so AUTO updates it rather than inserting again.
                */
                IF @adv_id > 0
                   AND
                   (
                       SELECT COUNT(*)
                       FROM dbo.tbl_lhs_advance
                       WHERE lhs_advance2lhs_head=@nLhsHeadRowId
                         AND ISNULL(isexcluded,0)<>1
                         AND ISNULL(amount,0)<>0
                   )=1
                   AND NOT EXISTS
                   (
                       SELECT 1
                       FROM dbo.TBL_VMASTER
                       WHERE _f_obj_id=@OBJ_ID
                         AND _f_row_id=@nLhsHeadRowId
                         AND vmaster2vouchertype=@vt_payment
                         AND Trans_type2app_list=@advance_purpose_id
                         AND source_detail_id=@adv_id
                   )
                   AND
                   (
                       SELECT COUNT(*)
                       FROM dbo.TBL_VMASTER
                       WHERE _f_obj_id=@OBJ_ID
                         AND _f_row_id=@nLhsHeadRowId
                         AND vmaster2vouchertype=@vt_payment
                         AND Trans_type2app_list IS NULL
                         AND ISNULL(source_detail_id,0)=0
                   )=1
                BEGIN
                    UPDATE dbo.TBL_VMASTER
                       SET Trans_type2app_list=@advance_purpose_id,
                           source_detail_id=@adv_id
                     WHERE _f_obj_id=@OBJ_ID
                       AND _f_row_id=@nLhsHeadRowId
                       AND vmaster2vouchertype=@vt_payment
                       AND Trans_type2app_list IS NULL
                       AND ISNULL(source_detail_id,0)=0;
                END

                IF EXISTS (SELECT 1 FROM @lines)
                BEGIN
                    EXEC dbo.lgt_sp_post_voucher @lines = @lines, @source_obj_id = @OBJ_ID, @source_row_id = @nLhsHeadRowId,
                     @voucher_type_id = @vt_payment, @doc_num = @lhsno,
                     @posting_purpose = 'ADVANCE',
                     @source_detail_id = @adv_id,     -- the real advance row id
                     @branch_id = @branch_id, @dept_id = @dept_id, @bus_acc_id = @bus_acc,
                     @user_id = @user_id, @fin_year_id = @fin_year,
                     @vch_date = @advance_vch_date,
                     @vch_doc_type_id = @doc_type, @remarks = @ra,
                     @chq_no=@adv_cheque_no,@chq_date=@adv_cheque_date,
                     @on_existing = 'AUTO', @caller = 'lgt_sp_account_posting_lhs_purchase',
                     @vmaster_row_id = @vmaster_id OUTPUT;
                END;

                DECLARE @receipt_head_id int=NEXT VALUE FOR dbo.seq_bill_receipts,
                        @receipt_detail_id int=NEXT VALUE FOR dbo.seq_bill_challans_det,
                        @bill_number varchar(20),
                        @payment_bill_type int=dbo.rwf_fn_getAppListElmRowId('BILL_TYPE','PAYMENT');
                EXEC dbo.lgt_sp_GetBillingRecieptNumber @branch_id,@bill_number OUTPUT;

                INSERT INTO dbo.TBL_BILL_RECEIPTS
                      (row_id,billdate,receipt_type,chq_dt,chq_no,chq_bank,bill_number,[status],
                       receipt_type2app_elm,bill_for2bus_cust,bill_type2app_elm,
                       bill_createdfor2bus_acc,bill_createdfor2bus_dept,bill_createdby2user,
                       total_inv_rec_amt,total_inv_est_amt,note,chq_bank2ledgers,is_edit,
                       bill_recfor2branch,_f_row_id,_f_obj_id)
                VALUES(@receipt_head_id,ISNULL(@adv_pay_date,@chlndate),'REC',@adv_cheque_date,
                       @adv_cheque_no,'',@bill_number,0,@adv_paymode_id,@vendor_id,
                       @payment_bill_type,@bus_acc,@dept_id,@user_id,@adv_amt,@adv_amt,
                       @adv_paymode,@adv_bank,0,@branch_id,@nLhsHeadRowId,@OBJ_ID);

                INSERT INTO dbo.TBL_BILL_CHALLANS_DET
                      (row_id,amount,bill_chal_det2bill_receipt,bill_chal2challan,balance,tds,excess_amt,recd_amt)
                VALUES(@receipt_detail_id,@adv_amt,@receipt_head_id,@challan_head_id,0,0,0,@adv_amt);

                FETCH NEXT FROM adv INTO @adv_id,@adv_amt,@adv_paymode,@adv_bank,@adv_branch,
                                         @adv_pay_date,@adv_cheque_no,@adv_cheque_date,@adv_paymode_id;
            END
            CLOSE adv; DEALLOCATE adv;

            -- roll the settled total onto the freight reference
            IF @parent_ref_id IS NOT NULL
                UPDATE dbo.[TBL_REFERENCE ]
                   SET Total_Received_Amount =
                       (SELECT ISNULL(SUM(ISNULL(amount,0)),0) FROM dbo.[TBL_REFERENCE ]
                        WHERE parent_ref2Reference = @parent_ref_id)
                 WHERE row_id = @parent_ref_id;
        END

        IF @own_tran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local','adv') >= 0 BEGIN CLOSE adv; DEALLOCATE adv; END
        IF @own_tran = 1 AND @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

SET NOEXEC OFF;   -- release the preflight guard
GO

