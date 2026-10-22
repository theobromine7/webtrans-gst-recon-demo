IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_extendedpostsave_additional_charges' AND type = 'P')
BEGIN
    DROP Procedure lgt_sp_extendedpostsave_additional_charges;
END
GO
create PROCEDURE lgt_sp_extendedpostsave_additional_charges
(
    @nAdditionalChargeHeadRowId int,
    @nLoginBranchRowId int
)
--select * from tbl_additional_charge_head where doc_no='AC2600023'
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;
        --delete if record exist 
        DELETE FROM [TBL_REFERENCE ]
        WHERE ref_vch_no2voucherdetail IN (
            SELECT row_id FROM TBL_VOUCHER_DETAIL 
            WHERE voucherdetail2vmaster IN (
                SELECT row_id FROM TBL_VMASTER 
                WHERE _f_row_id=@nAdditionalChargeHeadRowId AND _f_obj_id=100
            )
        );

        DELETE FROM TBL_VOUCHER_DETAIL
        WHERE voucherdetail2vmaster IN (
            SELECT row_id FROM TBL_VMASTER 
            WHERE _f_row_id=@nAdditionalChargeHeadRowId AND _f_obj_id=100
        );

        DELETE FROM TBL_VMASTER 
        WHERE _f_row_id=@nAdditionalChargeHeadRowId AND _f_obj_id=100;
		   declare @JournalVoucherType int=0,@vmaster2vouchertype int=0;

		   select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Purchase'  
  select @JournalVoucherType=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Journal' 
      
        DECLARE 
            @vmaster_row_id BIGINT,
            @vdetails_row_id BIGINT,
            @Parentreference_row_id BIGINT,
            @series_id VARCHAR(50),
            @total_amount FLOAT,
            @doc_no VARCHAR(50),
            @chlndate DATE,
            @branch BIGINT,
            @userId BIGINT,
            @Vendorledger INT,
            @chal_for2bus_cust INT,
            @siteid INT = 1,
            @vch_remarks VARCHAR(MAX)
		   ,@TdsAmount FLOAT = 0,
            @TdsLedger INT
			,@BusAccount int,
			@department int
		   ,@BiltyAmount float
			,@MunshiyanaAmount float
       
	   SELECT 
    @MunshiyanaAmount = SUM(CASE WHEN chh.chrg_code = 'MUN' THEN ISNULL(d.amount,0) ELSE 0 END),
    @BiltyAmount      = SUM(CASE WHEN chh.chrg_code = 'BILTY' THEN ISNULL(d.amount,0) ELSE 0 END)
FROM tbl_additional_charge_detail d
INNER JOIN TBL_CHRG_HEAD chh 
    ON chh.row_id = d.charge_head2chrg_head
WHERE d.parent2additional_charge_head = @nAdditionalChargeHeadRowId

        SELECT 
            @doc_no = doc_no,
			@BusAccount=busacc2bus_acc,
			@department=dept2bus_dept,
            @chlndate = doc_date,
            @branch = branch2branch,
            @userId = cast(create_user as int),
            @total_amount = charge_amount,
            @chal_for2bus_cust = vendor2bus_cust
			,@TdsAmount = ISNULL(tds_amount,0)  
        FROM tbl_additional_charge_head
        WHERE row_id = @nAdditionalChargeHeadRowId

        --IF @total_amount <= 0
        --    THROW 51001, 'Invalid Additional Charge Amount.', 1;
		 IF (@BusAccount is null)
        THROW 51004, 'Buisness Acount Should not Null', 1;
		 IF (@department IS NULL)
        THROW 51004, 'Department Acount Should not Null', 1;

        SET @vch_remarks = 'Additional Charge No: ' + @doc_no

        
        SELECT @Vendorledger = bus_cust_ledger2ledgers 
        FROM tbl_bus_cust 
        WHERE row_id = @chal_for2bus_cust

        IF @Vendorledger IS NULL OR NOT EXISTS 
        (SELECT 1 FROM tbl_ledgers WHERE row_id = @Vendorledger)
            THROW 51002, 'Vendor ledger not mapped.', 1;

     
        SELECT @vmaster_row_id = offset 
        FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 133

        UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 133

        SELECT @vmaster_row_id = POWER(2,28)*@siteid + ISNULL(@vmaster_row_id,1)

        DECLARE @tblseries_id TABLE(InvoiceNumber VARCHAR(50))

        INSERT INTO @tblseries_id
        EXEC lgt_sp_GetCashSeriesNumber @nLoginBranchRowId

        SELECT @series_id = InvoiceNumber FROM @tblseries_id

        INSERT INTO tbl_vmaster
        (
            row_id, vch_date, vch_remarks, create_date,
            doc_num, vmaster2vouchertype, vmaster2branch,
            vch_createdby2user, vch_status2app_elm,
            series_id, _f_row_id, _f_obj_id,vch_createdfor2bus_acc,vmaster2busdept
        )
        VALUES
        (
            @vmaster_row_id,  GETDATE(), @vch_remarks, GETDATE(),
            @doc_no, @vmaster2vouchertype, @branch,
            @userId, 268435647,
            @series_id, @nAdditionalChargeHeadRowId, 100
			,@BusAccount,@department
        )

        SELECT @vdetails_row_id = offset 
        FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 134

        UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 134

        SELECT @vdetails_row_id = POWER(2,28)*@siteid + ISNULL(@vdetails_row_id,1)

        INSERT INTO TBL_VOUCHER_DETAIL
        (
            row_id, amount, voucherdetail2vmaster,
            voucherdetail2ledgers, vch_amt_type2app_elm, narration
        )
        VALUES
        (
            @vdetails_row_id,
            @total_amount,
            @vmaster_row_id,
            @Vendorledger,
            268435634,   
            'Credit'
        )

       
        SELECT @Parentreference_row_id = offset 
        FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 136

        UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 136

        SELECT @Parentreference_row_id = POWER(2,28)*@siteid + ISNULL(@Parentreference_row_id,1)

        INSERT INTO [TBL_REFERENCE ]
        (
            row_id, referenceid, amount, referencedate,
            ref_vch_no2voucherdetail, ref_branch2branch,
            ref_type2app_elm, amt_type2app_elm,
            party2Buscust, Ref_FromDocument
        )
        VALUES
        (
            @Parentreference_row_id,
            @doc_no,
            @total_amount,
             GETDATE(),
            @vdetails_row_id,
            @branch,
            268435682,
            268435634,
            @chal_for2bus_cust,
            'ADDITIONAL CHARGE'
        )

       
        DECLARE @ChargeLedger BIGINT, @ChargeAmount FLOAT

        DECLARE curCharge CURSOR FOR
        SELECT 
            chh.chrg_expenses2ledger,
            SUM(ISNULL(d.amount,0))
        FROM tbl_additional_charge_detail d
        INNER JOIN TBL_CHRG_HEAD chh 
            ON chh.row_id = d.charge_head2chrg_head
        WHERE d.parent2additional_charge_head = @nAdditionalChargeHeadRowId
		AND chh.chrg_code  not IN ('@MUN','@BILTY')
        GROUP BY chh.chrg_expenses2ledger

        OPEN curCharge
        FETCH NEXT FROM curCharge INTO @ChargeLedger, @ChargeAmount

        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF @ChargeLedger IS NULL
                THROW 51003, 'Charge ledger not mapped.', 1;

            SELECT @vdetails_row_id = offset 
            FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 134

            UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 134

            SELECT @vdetails_row_id = POWER(2,28)*@siteid + ISNULL(@vdetails_row_id,1)

            INSERT INTO TBL_VOUCHER_DETAIL
			 (
            row_id, amount, voucherdetail2vmaster,
            voucherdetail2ledgers, vch_amt_type2app_elm, narration
        )
            VALUES
            (
                @vdetails_row_id,
                @ChargeAmount,
                @vmaster_row_id,
                @ChargeLedger,
                268435687,   
                'Debit'
            )

            FETCH NEXT FROM curCharge INTO @ChargeLedger, @ChargeAmount
        END

        CLOSE curCharge
        DEALLOCATE curCharge

		IF(@TdsAmount <> 0)
BEGIN

  
    SELECT TOP 1 @TdsLedger = ISNULL(tm.tds_nature2ledger,0) 
    FROM TBL_BUS_CUST bc
    INNER JOIN TBL_TDS_MASTER tds ON tds.row_id = bc.tds2tds_mastr
    INNER JOIN TBL_TDS_NATURE tm ON tm.row_id = tds.tds_master2tds_nature
    WHERE bc.row_id = @chal_for2bus_cust;

    IF (@TdsLedger = 0 OR @TdsLedger IS NULL)
        THROW 51004, 'Ledger Not Link to TDS.', 1;

    IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @TdsLedger)
        THROW 51005, 'TDS Ledger not available.', 1;


    SELECT @vmaster_row_id = offset 
    FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 133

    UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 133

    SELECT @vmaster_row_id = POWER(2,28)*@siteid + ISNULL(@vmaster_row_id,1)

    DECLARE @series_id4 VARCHAR(50)
    DECLARE @tblseries_id4 TABLE(InvoiceNumber VARCHAR(50))

    INSERT INTO @tblseries_id4
    EXEC lgt_sp_GetCashSeriesNumber @nLoginBranchRowId

    SELECT @series_id4 = InvoiceNumber FROM @tblseries_id4

    SET @vch_remarks = 'Additional Charge TDS - ' + @doc_no

    INSERT INTO tbl_vmaster
    (
        row_id, vch_date, vch_remarks, create_date,
        doc_num, vmaster2vouchertype, vmaster2branch,
        vch_createdby2user, vch_status2app_elm,
        series_id, _f_row_id, _f_obj_id,vch_createdfor2bus_acc,vmaster2busdept
    )
    VALUES
    (
        @vmaster_row_id,  GETDATE(), @vch_remarks, GETDATE(),
        @doc_no, @JournalVoucherType, @branch,
        @userId, 268435647,
        @series_id4, @nAdditionalChargeHeadRowId, 100,@BusAccount,@department
    )

   
    SELECT @vdetails_row_id = offset 
    FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 134

    UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 134

    SELECT @vdetails_row_id = POWER(2,28)*@siteid + ISNULL(@vdetails_row_id,1)

    INSERT INTO TBL_VOUCHER_DETAIL
	 (
            row_id, amount, voucherdetail2vmaster,
            voucherdetail2ledgers, vch_amt_type2app_elm, narration
        )
    VALUES
    (
        @vdetails_row_id,
        @TdsAmount,
        @vmaster_row_id,
        @Vendorledger,
        268435687, 
        'TDS Debit'
    )
	

	SELECT @Parentreference_row_id = offset 
        FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 136

        UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 136

        SELECT @Parentreference_row_id = POWER(2,28)*@siteid + ISNULL(@Parentreference_row_id,1)

        INSERT INTO [TBL_REFERENCE ]
        (
            row_id, referenceid, amount, referencedate,
            ref_vch_no2voucherdetail, ref_branch2branch,
            ref_type2app_elm, amt_type2app_elm,
            party2Buscust, Ref_FromDocument
        )
        VALUES
        (
            @Parentreference_row_id,
            @doc_no,
            @TdsAmount,
            GETDATE(),
            @vdetails_row_id,
            @branch,
            268435683,
            268435687,
            @chal_for2bus_cust,
            'ADDITIONAL CHARGE'
        ) 
  
    SELECT @vdetails_row_id = offset 
    FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 134

    UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 134

    SELECT @vdetails_row_id = POWER(2,28)*@siteid + ISNULL(@vdetails_row_id,1)

    INSERT INTO TBL_VOUCHER_DETAIL
	 (
            row_id, amount, voucherdetail2vmaster,
            voucherdetail2ledgers, vch_amt_type2app_elm, narration
        )
    VALUES
    (
        @vdetails_row_id,
        @TdsAmount,
        @vmaster_row_id,
        @TdsLedger,
        268435634,  
        'TDS Credit'
    )

END
IF(@MunshiyanaAmount <> 0)
BEGIN

    DECLARE @MunLedger INT

    SELECT TOP 1 @MunLedger = chrg_expenses2ledger
    FROM TBL_CHRG_HEAD 
    WHERE chrg_code = 'MUN'

    IF @MunLedger IS NULL
        THROW 51006, 'Munshiyana Ledger missing.', 1;


    SELECT @vmaster_row_id = offset 
    FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 133

    UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 133

    SELECT @vmaster_row_id = POWER(2,28)*@siteid + ISNULL(@vmaster_row_id,1)

    DECLARE @series_id_mun VARCHAR(50)
    DECLARE @tblseries_mun TABLE(InvoiceNumber VARCHAR(50))

    INSERT INTO @tblseries_mun
    EXEC lgt_sp_GetCashSeriesNumber @nLoginBranchRowId

    SELECT @series_id_mun = InvoiceNumber FROM @tblseries_mun

    SET @vch_remarks = 'Additional Charge MUNSHIYANA - ' + @doc_no

    INSERT INTO tbl_vmaster
	 (
        row_id, vch_date, vch_remarks, create_date,
        doc_num, vmaster2vouchertype, vmaster2branch,
        vch_createdby2user, vch_status2app_elm,
        series_id, _f_row_id, _f_obj_id,vch_createdfor2bus_acc,vmaster2busdept
    )
    VALUES
    (
        @vmaster_row_id, GETDATE(), @vch_remarks, GETDATE(),
        @doc_no, @JournalVoucherType, @branch,
        @userId, 268435647,
        @series_id_mun, @nAdditionalChargeHeadRowId, 100,@BusAccount,@department
    )

   
    SELECT @vdetails_row_id = offset 
    FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 134

    UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 134

    SELECT @vdetails_row_id = POWER(2,28)*@siteid + ISNULL(@vdetails_row_id,1)

    INSERT INTO TBL_VOUCHER_DETAIL
	 (
            row_id, amount, voucherdetail2vmaster,
            voucherdetail2ledgers, vch_amt_type2app_elm, narration
        )
    VALUES
    (
        @vdetails_row_id,
        @MunshiyanaAmount,
        @vmaster_row_id,
        @Vendorledger,
        268435687,
        'Munshiyana Debit'
    )

   
    SELECT @Parentreference_row_id = offset 
    FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 136

    UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 136

    SELECT @Parentreference_row_id = POWER(2,28)*@siteid + ISNULL(@Parentreference_row_id,1)

    INSERT INTO [TBL_REFERENCE ]
	 (
            row_id, referenceid, amount, referencedate,
            ref_vch_no2voucherdetail, ref_branch2branch,
            ref_type2app_elm, amt_type2app_elm,
            party2Buscust, Ref_FromDocument
        )
    VALUES
    (
        @Parentreference_row_id,
        @doc_no,
        @MunshiyanaAmount,
        GETDATE(),
        @vdetails_row_id,
        @branch,
        268435683,
        268435687,
        @chal_for2bus_cust,
        'ADDITIONAL CHARGE'
    )

    
    SELECT @vdetails_row_id = offset 
    FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 134

    UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 134

    SELECT @vdetails_row_id = POWER(2,28)*@siteid + ISNULL(@vdetails_row_id,1)

    INSERT INTO TBL_VOUCHER_DETAIL
	 (
            row_id, amount, voucherdetail2vmaster,
            voucherdetail2ledgers, vch_amt_type2app_elm, narration
        )
    VALUES
    (
        @vdetails_row_id,
        @MunshiyanaAmount,
        @vmaster_row_id,
        @MunLedger,
        268435634,
        'Munshiyana Credit'
    )

END
IF(@BiltyAmount <> 0)
BEGIN

    DECLARE @BiltyLedger INT

    SELECT TOP 1 @BiltyLedger = chrg_expenses2ledger
    FROM TBL_CHRG_HEAD 
    WHERE chrg_code = 'BILTY'

    IF @BiltyLedger IS NULL
        THROW 51007, 'Bilty Ledger missing.', 1;

  
    SELECT @vmaster_row_id = offset 
    FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 133

    UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 133

    SELECT @vmaster_row_id = POWER(2,28)*@siteid + ISNULL(@vmaster_row_id,1)

    DECLARE @series_id_bilty VARCHAR(50)
    DECLARE @tblseries_bilty TABLE(InvoiceNumber VARCHAR(50))

    INSERT INTO @tblseries_bilty
    EXEC lgt_sp_GetCashSeriesNumber @nLoginBranchRowId

    SELECT @series_id_bilty = InvoiceNumber FROM @tblseries_bilty

    SET @vch_remarks = 'Additional Charge BILTY - ' + @doc_no

    INSERT INTO tbl_vmaster
	 (
        row_id, vch_date, vch_remarks, create_date,
        doc_num, vmaster2vouchertype, vmaster2branch,
        vch_createdby2user, vch_status2app_elm,
        series_id, _f_row_id, _f_obj_id,vch_createdfor2bus_acc,vmaster2busdept
    )
    VALUES
    (
        @vmaster_row_id, GETDATE(), @vch_remarks, GETDATE(),
        @doc_no, @JournalVoucherType, @branch,
        @userId, 268435647,
        @series_id_bilty, @nAdditionalChargeHeadRowId, 100,@BusAccount,@department
    )

   
    SELECT @vdetails_row_id = offset 
    FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 134

    UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 134

    SELECT @vdetails_row_id = POWER(2,28)*@siteid + ISNULL(@vdetails_row_id,1)

    INSERT INTO TBL_VOUCHER_DETAIL
	 (
            row_id, amount, voucherdetail2vmaster,
            voucherdetail2ledgers, vch_amt_type2app_elm, narration
        )
    VALUES
    (
        @vdetails_row_id,
        @BiltyAmount,
        @vmaster_row_id,
        @Vendorledger,
        268435687,
        'Bilty Debit'
    )

 
    SELECT @Parentreference_row_id = offset 
    FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 136

    UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 136

    SELECT @Parentreference_row_id = POWER(2,28)*@siteid + ISNULL(@Parentreference_row_id,1)

    INSERT INTO [TBL_REFERENCE ]
	 (
            row_id, referenceid, amount, referencedate,
            ref_vch_no2voucherdetail, ref_branch2branch,
            ref_type2app_elm, amt_type2app_elm,
            party2Buscust, Ref_FromDocument
        )
    VALUES
    (
        @Parentreference_row_id,
        @doc_no,
        @BiltyAmount,
        GETDATE(),
        @vdetails_row_id,
        @branch,
        268435683,
        268435687,
        @chal_for2bus_cust,
        'ADDITIONAL CHARGE'
    )

    
    SELECT @vdetails_row_id = offset 
    FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 134

    UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 134

    SELECT @vdetails_row_id = POWER(2,28)*@siteid + ISNULL(@vdetails_row_id,1)

    INSERT INTO TBL_VOUCHER_DETAIL
	 (
            row_id, amount, voucherdetail2vmaster,
            voucherdetail2ledgers, vch_amt_type2app_elm, narration
        )
    VALUES
    (
        @vdetails_row_id,
        @BiltyAmount,
        @vmaster_row_id,
        @BiltyLedger,
        268435634,
        'Bilty Credit'
    )

END
     
        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END