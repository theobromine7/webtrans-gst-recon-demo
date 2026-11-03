CREATE OR ALTER PROCEDURE dbo.lgt_sp_first_mile_account_posting
(
    @FmileHeadID       int,
    @LoginBranchID     int,
    @LoginAccountID    int,
    @LoginUserID       int,
    @LoginDeptID       int,
    @isNew             int,
    @finYearID         int,
    @LoginGodownId     int = NULL
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @source_obj_id     int,
        @vendor_id         int,
        @vendor_ledger     int,
        @branch_ledger     int,
        @first_mile_no     varchar(200),
        @fm_date           datetime2,
        @purchase_amount   decimal(19,4),
        @advance_amount    decimal(19,4),
        @purchase_vt       int,
        @payment_vt        int,
        @new_reference     int,
        @against_reference int,
        @challan_doc_type  int,
        @booking_bp        int,
        @override_ledger   int = 0,
        @challan_head_id   int,
        @purchase_master_id int,
        @payment_master_id int,
        @parent_ref_id     int,
        @remarks           varchar(500),
        @stop_advance      int = 0;

    SELECT TOP (1) @source_obj_id = tbl_id
    FROM dbo.tbl_nms
    WHERE LOWER(name) = 'firstmile_head';

    IF @source_obj_id IS NULL
        THROW 51101, 'First Mile object mapping is missing in tbl_nms.', 1;

    SELECT @vendor_id = ISNULL(vendor2bus_Cust,0),
           @first_mile_no = firstmile_no,
           @fm_date = fmdate
    FROM dbo.TBL_FIRSTMILE_HEAD
    WHERE row_id = @FmileHeadID;

    IF @first_mile_no IS NULL
        THROW 51102, 'First Mile document was not found or its number is missing.', 1;
    IF @fm_date IS NULL
        THROW 51103, 'First Mile date is missing.', 1;
    IF ISNULL(@vendor_id,0) = 0
        THROW 51104, 'First Mile vehicle vendor is missing.', 1;

    SELECT @vendor_ledger = bus_cust_ledger2ledgers
    FROM dbo.tbl_bus_cust
    WHERE row_id = @vendor_id;

    IF ISNULL(@vendor_ledger,0) = 0
        THROW 51105, 'First Mile vehicle vendor is not linked to a ledger.', 1;

    SELECT @branch_ledger = branches2ledgers
    FROM dbo.TBL_BRANCH
    WHERE row_id = @LoginBranchID;

    SET @purchase_vt = dbo.lgt_fn_voucher_type('Purchase');
    SET @payment_vt  = dbo.lgt_fn_voucher_type('Payment');
    SET @new_reference = dbo.rwf_fn_getAppListElmRowId('REFERNCE_TYPE','NEWREFERENCE');
    SET @against_reference = dbo.rwf_fn_getAppListElmRowId('REFERNCE_TYPE','AGAINSTREFERENCE');
    SET @challan_doc_type = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','FIRSTMILE');
    SET @booking_bp = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');

    SELECT TOP (1) @stop_advance = ISNULL(TRY_CONVERT(int,def_value),0)
    FROM dbo.TBL_APP_CONFIG_VAR
    WHERE var_name = 'Lgt_Is_StopAdvancePosting';

    SELECT @purchase_amount = CONVERT(decimal(19,4),ISNULL(SUM(ISNULL(fc.amount,0)),0))
    FROM dbo.TBL_FIRSTMILE_CHARGES fc
    JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id = fc.fm_purchase_chrg2chrg_head
    WHERE fc.fm_purchase_chrg2fm_head = @FmileHeadID
      AND ch.chrg_code NOT IN ('@BAL','@Adv');

    SELECT @advance_amount = CONVERT(decimal(19,4),ISNULL(SUM(ISNULL(fc.amount,0)),0))
    FROM dbo.TBL_FIRSTMILE_CHARGES fc
    JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id = fc.fm_purchase_chrg2chrg_head
    WHERE fc.fm_purchase_chrg2fm_head = @FmileHeadID
      AND ch.chrg_code = '@Adv';

    SET @remarks = CONCAT('First Mile Number: ',@first_mile_no,' ; ');

    DECLARE @own_transaction bit = 0;
    IF @@TRANCOUNT = 0
    BEGIN
        BEGIN TRANSACTION;
        SET @own_transaction = 1;
    END;

    BEGIN TRY
        IF @isNew = 1
        BEGIN
            DECLARE @challan_no varchar(20), @new_challan_id bigint;
            EXEC dbo.lgt_sp_GetChallenHeadNumber @LoginBranchID, @challan_no OUTPUT;
            EXEC dbo.lgt_sp_CreateRowID 1, 122, @new_challan_id OUTPUT;
            SET @challan_head_id = CONVERT(int,@new_challan_id);

            INSERT INTO dbo.TBL_CHALLEN_HEAD
            (
                row_id, challen_id, create_dt, total_amount,
                chal_createdby2branch, chal_createdfor2bus_acc,
                chal_createdby2user, chal_createdfor2bus_dept,
                chal_type2app_elm, chal_doc_type2app_elm,
                chal_sale_sub_type, _f_row_id, _f_obj_id,
                chal_for2bus_cust, challen_god2godown
            )
            VALUES
            (
                @challan_head_id, @challan_no, @fm_date, @purchase_amount,
                @LoginBranchID, @LoginAccountID, @LoginUserID, @LoginDeptID,
                268435627, @challan_doc_type, 'PR', @FmileHeadID,
                @source_obj_id, @vendor_id, @LoginGodownId
            );
        END
        ELSE
        BEGIN
            SELECT @challan_head_id = row_id
            FROM dbo.TBL_CHALLEN_HEAD
            WHERE _f_row_id = @FmileHeadID AND _f_obj_id = @source_obj_id;

            IF @challan_head_id IS NOT NULL
            BEGIN
                UPDATE dbo.TBL_CHALLEN_HEAD
                   SET total_amount = @purchase_amount,
                       chal_for2bus_cust = @vendor_id
                 WHERE row_id = @challan_head_id;

                DELETE FROM dbo.TBL_CHALLEN_DETAILS
                WHERE document_id = CONVERT(varchar(100),@first_mile_no);

                DELETE FROM dbo.TBL_CHALLEN_DOCUMENTS
                WHERE _f_row_id = @FmileHeadID AND _f_obj_id = @source_obj_id;
            END;
        END;

        IF @purchase_amount > 0
        BEGIN
            IF @challan_head_id IS NULL
                THROW 51106, 'First Mile challan header is missing.', 1;

            DECLARE @challan_document_id bigint;
            EXEC dbo.lgt_sp_CreateRowID 1, 124, @challan_document_id OUTPUT;

            INSERT INTO dbo.TBL_CHALLEN_DOCUMENTS
                (row_id, document_id, document_fld, chal_docs2chal_head, _f_row_id, _f_obj_id)
            VALUES
                (CONVERT(int,@challan_document_id), @first_mile_no, @first_mile_no,
                 @challan_head_id, @FmileHeadID, @source_obj_id);

            UPDATE dbo.TBL_FIRSTMILE_CHARGES
               SET fm_purchase_chrg2challen_head = @challan_head_id
             WHERE fm_purchase_chrg2fm_head = @FmileHeadID;

            INSERT INTO dbo.TBL_CHALLEN_DETAILS
                (row_id, charges_amount, chal_charges2charg_head, chal_for2chal_head,
                 chal_chrg_bp2app_elm, document_id, createdate)
            SELECT CONVERT(int,NEXT VALUE FOR dbo.seq_challen_details
                               OVER (ORDER BY fc.fm_purchase_chrg2chrg_head)),
                   fc.amount, fc.fm_purchase_chrg2chrg_head, @challan_head_id,
                   @booking_bp, @first_mile_no, SYSDATETIME()
            FROM dbo.TBL_FIRSTMILE_CHARGES fc
            JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id = fc.fm_purchase_chrg2chrg_head
            WHERE fc.fm_purchase_chrg2fm_head = @FmileHeadID
              AND ISNULL(fc.amount,0) > 0
              AND ch.chrg_code NOT IN ('@BAL','@Adv');

            SELECT TOP (1) @override_ledger = ISNULL(TRY_CONVERT(int,def_value),0)
            FROM dbo.TBL_APP_CONFIG_VAR
            WHERE var_name = 'DRSPostingLEDGER';

            DECLARE @purchase_lines dbo.LGT_VoucherLine;

            IF ISNULL(@override_ledger,0) = 0
            BEGIN
                INSERT INTO @purchase_lines
                    (line_no, ledger_id, dr_cr, amount, narration)
                SELECT ROW_NUMBER() OVER (ORDER BY ch.chrg_expenses2ledger),
                       ch.chrg_expenses2ledger, 'DR',
                       CONVERT(decimal(19,4),SUM(ISNULL(fc.amount,0))),
                       'First Mile purchase charge'
                FROM dbo.TBL_FIRSTMILE_CHARGES fc
                JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id = fc.fm_purchase_chrg2chrg_head
                WHERE fc.fm_purchase_chrg2fm_head = @FmileHeadID
                  AND ch.chrg_code NOT IN ('@BAL','@Adv')
                GROUP BY ch.chrg_expenses2ledger
                HAVING SUM(ISNULL(fc.amount,0)) > 0;
            END
            ELSE
            BEGIN
                INSERT INTO @purchase_lines
                    (line_no, ledger_id, dr_cr, amount, narration)
                VALUES (1,@override_ledger,'DR',@purchase_amount,'First Mile purchase charge');
            END;

            IF EXISTS (SELECT 1 FROM @purchase_lines WHERE ISNULL(ledger_id,0) = 0)
                THROW 51107, 'A First Mile charge head is not mapped to an expense ledger.', 1;

            INSERT INTO @purchase_lines
            (
                line_no, ledger_id, dr_cr, amount, narration,
                reference_id, reference_date, reference_type,
                party_id, ref_from_doc
            )
            SELECT ISNULL(MAX(line_no),0) + 1, @vendor_ledger, 'CR',
                   @purchase_amount, 'First Mile purchase - vendor',
                   @first_mile_no, @fm_date, @new_reference,
                   @vendor_id, 'FIRSTMILE'
            FROM @purchase_lines;

            DECLARE @purchase_series varchar(50);
            EXEC dbo.lgt_sp_GetSeriesNumber @LoginBranchID, @purchase_series OUTPUT;

            IF EXISTS (SELECT 1 FROM @purchase_lines)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher
                     @lines             = @purchase_lines,
                     @source_obj_id     = @source_obj_id,
                     @source_row_id     = @FmileHeadID,
                     @voucher_type_id   = @purchase_vt,
                     @doc_num           = @first_mile_no,
                     @posting_purpose   = 'PURCHASE',
                     @source_detail_id  = 0,
                     @branch_id         = @LoginBranchID,
                     @dept_id           = @LoginDeptID,
                     @bus_acc_id        = @LoginAccountID,
                     @user_id           = @LoginUserID,
                     @fin_year_id       = @finYearID,
                     @vch_date          = @fm_date,
                     @remarks           = @remarks,
                     @series_id         = @purchase_series,
                     @on_existing       = 'AUTO',
                     @caller            = 'lgt_sp_first_mile_account_posting',
                     @vmaster_row_id    = @purchase_master_id OUTPUT;
            END;

            UPDATE dbo.TBL_VMASTER SET APIEntry = 0 WHERE row_id = @purchase_master_id;

            SELECT TOP (1) @parent_ref_id = r.row_id
            FROM dbo.[TBL_REFERENCE ] r
            JOIN dbo.TBL_VOUCHER_DETAIL d ON d.row_id = r.ref_vch_no2voucherdetail
            WHERE d.voucherdetail2vmaster = @purchase_master_id
              AND r.ref_type2app_elm = @new_reference
            ORDER BY r.row_id;
        END
        ELSE IF EXISTS
        (
            SELECT 1 FROM dbo.TBL_VMASTER
            WHERE _f_obj_id = @source_obj_id
              AND _f_row_id = @FmileHeadID
              AND source_detail_id = 0
              AND Trans_type2app_list = dbo.rwf_fn_getAppListElmRowId('TRANS_ADV_TYPE','PURCHASE')
        )
        BEGIN
            DECLARE @cancelled_purchase int, @reversed_purchase int;
            EXEC dbo.lgt_sp_cancel_posting
                 @source_obj_id = @source_obj_id, @source_row_id = @FmileHeadID,
                 @reason = 'First Mile purchase amount was removed during edit.',
                 @user_id = @LoginUserID, @posting_purpose = 'PURCHASE',
                 @source_detail_id = 0, @cancelled = @cancelled_purchase OUTPUT,
                 @reversed = @reversed_purchase OUTPUT;
        END;

        IF @advance_amount > 0 AND ISNULL(@stop_advance,0) <> 1
        BEGIN
            IF ISNULL(@branch_ledger,0) = 0
                THROW 51108, 'Login branch is not linked to a ledger.', 1;

            IF @parent_ref_id IS NULL
            BEGIN
                SELECT TOP (1) @parent_ref_id = r.row_id
                FROM dbo.TBL_VMASTER m
                JOIN dbo.TBL_VOUCHER_DETAIL d ON d.voucherdetail2vmaster = m.row_id
                JOIN dbo.[TBL_REFERENCE ] r ON r.ref_vch_no2voucherdetail = d.row_id
                WHERE m._f_obj_id = @source_obj_id
                  AND m._f_row_id = @FmileHeadID
                  AND r.ref_type2app_elm = @new_reference
                  AND r.referenceid = @first_mile_no
                ORDER BY r.row_id DESC;
            END;

            DECLARE @advance_lines dbo.LGT_VoucherLine;
            INSERT INTO @advance_lines
            (
                line_no, ledger_id, dr_cr, amount, narration,
                reference_id, reference_date, reference_type,
                party_id, ref_from_doc, parent_ref_id
            )
            VALUES
                (1,@vendor_ledger,'DR',@advance_amount,'First Mile advance - vendor',
                 @first_mile_no,@fm_date,@against_reference,@vendor_id,'FIRSTMILE',@parent_ref_id),
                (2,@branch_ledger,'CR',@advance_amount,'First Mile advance - branch',
                 NULL,NULL,NULL,NULL,NULL,NULL);

            DECLARE @advance_series varchar(50);
            EXEC dbo.lgt_sp_GetSeriesNumber @LoginBranchID, @advance_series OUTPUT;

            IF EXISTS (SELECT 1 FROM @advance_lines)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher
                     @lines             = @advance_lines,
                     @source_obj_id     = @source_obj_id,
                     @source_row_id     = @FmileHeadID,
                     @voucher_type_id   = @payment_vt,
                     @doc_num           = @first_mile_no,
                     @posting_purpose   = 'ADVANCE',
                     @source_detail_id  = 0,
                     @branch_id         = @LoginBranchID,
                     @dept_id           = @LoginDeptID,
                     @bus_acc_id        = @LoginAccountID,
                     @user_id           = @LoginUserID,
                     @fin_year_id       = @finYearID,
                     @vch_date          = @fm_date,
                     @vch_doc_type_id   = @challan_doc_type,
                     @remarks           = @remarks,
                     @series_id         = @advance_series,
                     @on_existing       = 'AUTO',
                     @caller            = 'lgt_sp_first_mile_account_posting',
                     @vmaster_row_id    = @payment_master_id OUTPUT;
            END;

            UPDATE dbo.TBL_VMASTER SET APIEntry = 0 WHERE row_id = @payment_master_id;

            IF @parent_ref_id IS NOT NULL
                UPDATE dbo.[TBL_REFERENCE ]
                   SET Total_Received_Amount =
                       (SELECT ISNULL(SUM(ISNULL(amount,0)),0)
                        FROM dbo.[TBL_REFERENCE ]
                        WHERE parent_ref2Reference = @parent_ref_id)
                 WHERE row_id = @parent_ref_id;
        END
        ELSE IF EXISTS
        (
            SELECT 1 FROM dbo.TBL_VMASTER
            WHERE _f_obj_id = @source_obj_id
              AND _f_row_id = @FmileHeadID
              AND source_detail_id = 0
              AND Trans_type2app_list = dbo.rwf_fn_getAppListElmRowId('TRANS_ADV_TYPE','ADVANCE')
        )
        BEGIN
            DECLARE @cancelled_advance int, @reversed_advance int;
            EXEC dbo.lgt_sp_cancel_posting
                 @source_obj_id = @source_obj_id, @source_row_id = @FmileHeadID,
                 @reason = 'First Mile advance amount was removed or advance posting is stopped.',
                 @user_id = @LoginUserID, @posting_purpose = 'ADVANCE',
                 @source_detail_id = 0, @cancelled = @cancelled_advance OUTPUT,
                 @reversed = @reversed_advance OUTPUT;
        END;

        IF @own_transaction = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @own_transaction = 1 AND XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
