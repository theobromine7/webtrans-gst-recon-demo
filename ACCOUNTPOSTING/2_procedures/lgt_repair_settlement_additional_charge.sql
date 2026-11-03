SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @SettlementHeadId int = 500036082;
DECLARE @SettlementNo varchar(50) = '2601904136';
DECLARE @CommitChange bit = 0; -- 0 preview, 1 repair

IF NOT EXISTS
(
    SELECT 1
    FROM dbo.tbl_settlement_head
    WHERE row_id = @SettlementHeadId
      AND settlement_no = @SettlementNo
)
    THROW 51210, 'Settlement head and settlement number do not match.', 1;

SELECT
    sd.row_id AS settlement_detail_row_id,
    sd.challen2challen_head,
    ch.challen_id,
    sd.additionalcharge,
    adc.row_id AS existing_adc_row_id,
    adc.charges_amount AS existing_adc_amount,
    CONVERT(decimal(19,4), sd.additionalcharge) AS required_adc_amount
FROM dbo.TBL_settlement_detail AS sd
LEFT JOIN dbo.TBL_CHALLEN_HEAD_SALES AS ch
    ON ch.row_id = sd.challen2challen_head
OUTER APPLY
(
    SELECT TOP (1) ccs.row_id, ccs.charges_amount
    FROM dbo.TBL_CHALLEN_CHARGES_SALES AS ccs
    INNER JOIN dbo.TBL_CHRG_HEAD AS charge_head
        ON charge_head.row_id = ccs.chal_charges2charg_head
       AND charge_head.chrg_code = '@ADC'
    WHERE ccs.chal_for2chal_head = sd.challen2challen_head
    ORDER BY ccs.row_id
) AS adc
WHERE sd.set_for2st_head = @SettlementHeadId
ORDER BY sd.row_id;

IF @CommitChange = 0
BEGIN
    PRINT 'PREVIEW ONLY. Set @CommitChange = 1 to repair non-zero additional charges.';
    RETURN;
END;

DECLARE @ADCHeadId int =
(
    SELECT TOP (1) row_id
    FROM dbo.TBL_CHRG_HEAD
    WHERE chrg_code = '@ADC'
    ORDER BY row_id
);

IF ISNULL(@ADCHeadId, 0) = 0
    THROW 51211, 'Charge head @ADC was not found.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @ChallanHeadId int;
    DECLARE @AdditionalCharge decimal(19,4);
    DECLARE @NewChargeRowId int;

    DECLARE repair_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT challen2challen_head, CONVERT(decimal(19,4), additionalcharge)
        FROM dbo.TBL_settlement_detail
        WHERE set_for2st_head = @SettlementHeadId
          AND challen2challen_head IS NOT NULL
          AND ISNULL(additionalcharge, 0) <> 0
        ORDER BY row_id;

    OPEN repair_cursor;
    FETCH NEXT FROM repair_cursor INTO @ChallanHeadId, @AdditionalCharge;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF EXISTS
        (
            SELECT 1
            FROM dbo.TBL_CHALLEN_CHARGES_SALES
            WHERE chal_for2chal_head = @ChallanHeadId
              AND chal_charges2charg_head = @ADCHeadId
        )
        BEGIN
            UPDATE dbo.TBL_CHALLEN_CHARGES_SALES
            SET charges_amount = @AdditionalCharge,
                updatedate = GETDATE()
            WHERE chal_for2chal_head = @ChallanHeadId
              AND chal_charges2charg_head = @ADCHeadId;
        END
        ELSE
        BEGIN
            SET @NewChargeRowId = NEXT VALUE FOR dbo.seq_CHALLEN_CHARGES_SALES;

            INSERT INTO dbo.TBL_CHALLEN_CHARGES_SALES
            (
                row_id, chal_for2chal_head, chal_charges2charg_head,
                charges_amount, _f_row_id, _f_obj_id, createdate,
                chal_for2challr_head, chal_chrg_bp2app_elm
            )
            SELECT TOP (1)
                @NewChargeRowId, @ChallanHeadId, @ADCHeadId,
                @AdditionalCharge, ccs._f_row_id, ccs._f_obj_id, GETDATE(),
                ccs.chal_for2challr_head, ccs.chal_chrg_bp2app_elm
            FROM dbo.TBL_CHALLEN_CHARGES_SALES AS ccs
            WHERE ccs.chal_for2chal_head = @ChallanHeadId
            ORDER BY ccs.row_id;

            IF @@ROWCOUNT = 0
                THROW 51212, 'Cannot create @ADC charge because the challan has no charge-template row.', 1;
        END;

        FETCH NEXT FROM repair_cursor INTO @ChallanHeadId, @AdditionalCharge;
    END;

    CLOSE repair_cursor;
    DEALLOCATE repair_cursor;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF CURSOR_STATUS('local', 'repair_cursor') >= 0
    BEGIN
        CLOSE repair_cursor;
        DEALLOCATE repair_cursor;
    END;
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT
    sd.row_id AS settlement_detail_row_id,
    ch.challen_id,
    sd.additionalcharge,
    ccs.row_id AS adc_charge_row_id,
    ccs.charges_amount AS adc_charge_amount,
    CAST('REPAIR COMPLETED' AS varchar(50)) AS result
FROM dbo.TBL_settlement_detail AS sd
INNER JOIN dbo.TBL_CHALLEN_HEAD_SALES AS ch
    ON ch.row_id = sd.challen2challen_head
INNER JOIN dbo.TBL_CHALLEN_CHARGES_SALES AS ccs
    ON ccs.chal_for2chal_head = sd.challen2challen_head
   AND ccs.chal_charges2charg_head = @ADCHeadId
WHERE sd.set_for2st_head = @SettlementHeadId
  AND ISNULL(sd.additionalcharge, 0) <> 0
ORDER BY sd.row_id;
