IF EXISTS
(
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_Check_Advance_validations')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_Check_Advance_validations;
END
GO

CREATE PROCEDURE lgt_sp_Check_Advance_validations
(
    @nRowId INT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @lhsRowId INT,
        @LhsNo VARCHAR(50),
        @FreightRowId INT,
        @FreightAmount FLOAT,
        @AdvanceAmount FLOAT,
        @ErrorMessage NVARCHAR(500);

    -- Freight Charge Head
    SELECT @FreightRowId = row_id
    FROM TBL_CHRG_HEAD
    WHERE chrg_code = '@FRT';

    DECLARE lhs_cursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT DISTINCT lh.row_id
    FROM TBL_LHS_HEAD lh
    INNER JOIN TBL_LHS_ADVANCE ad
        ON ad.lhs_advance2lhs_head = lh.row_id
    WHERE ad.triprow_id = @nRowId;

    OPEN lhs_cursor;

    FETCH NEXT FROM lhs_cursor INTO @lhsRowId;

    WHILE @@FETCH_STATUS = 0
    BEGIN

        -- LHS No
        SELECT @LhsNo = lhs_no
        FROM TBL_LHS_HEAD
        WHERE row_id = @lhsRowId;

        -- Freight Amount
        SELECT
            @FreightAmount = ISNULL(amount,0)
        FROM TBL_LHS_CHARGES
        WHERE lhs_chrg_det2lhs_head = @lhsRowId
          AND lhs_chrg_hd2chrg_hd = @FreightRowId;

        
        SELECT
            @AdvanceAmount = ISNULL(SUM(amount),0)
        FROM TBL_LHS_ADVANCE
        WHERE lhs_advance2lhs_head = @lhsRowId;

        
        IF (@AdvanceAmount > @FreightAmount)
        BEGIN
            SET @ErrorMessage =
                'LHS No "' + @LhsNo +
                '" Advance Amount (' + CAST(@AdvanceAmount AS VARCHAR(30)) +
                ') should be less than or equal to Freight Amount (' +
                CAST(@FreightAmount AS VARCHAR(30)) + ').';

            THROW 50001, @ErrorMessage, 1;
        END

        FETCH NEXT FROM lhs_cursor INTO @lhsRowId;
    END

    CLOSE lhs_cursor;
    DEALLOCATE lhs_cursor;

	DECLARE
    @TempoSheetRowId INT,
    @TempoSheetNo VARCHAR(50),
    @TemFreightAmount FLOAT,
    @TempoSheetAdvance FLOAT,
    @AdvanceRowId INT;

SELECT @AdvanceRowId = row_id
FROM TBL_CHRG_HEAD
WHERE chrg_code = '@ADV';

DECLARE temposheet_cursor CURSOR LOCAL FAST_FORWARD FOR
SELECT row_id
FROM TBL_TEMPOSHEET_HEAD
WHERE ts_head2trip = @nRowId;

OPEN temposheet_cursor;

FETCH NEXT FROM temposheet_cursor INTO @TempoSheetRowId;

WHILE @@FETCH_STATUS = 0
BEGIN

    -- Tempo Sheet Number
    SELECT @TempoSheetNo = temposheet_no     
    FROM TBL_TEMPOSHEET_HEAD
    WHERE row_id = @TempoSheetRowId;

    -- Freight Amount
    SELECT
        @TemFreightAmount = ISNULL(amount,0)
    FROM TBL_TS_PURCHASE_CHARGES
    WHERE ts_purchase_chrg2chrg_head = @FreightRowId
      AND ts_purchase_chrg2ts_head = @TempoSheetRowId;

    -- Advance Amount
    SELECT
        @TempoSheetAdvance = ISNULL(amount,0)
    FROM TBL_TS_PURCHASE_CHARGES
    WHERE ts_purchase_chrg2chrg_head = @AdvanceRowId
      AND ts_purchase_chrg2ts_head = @TempoSheetRowId;

    IF (@TempoSheetAdvance > @TemFreightAmount)
    BEGIN
        SET @ErrorMessage =
            'Tempo Sheet "' + ISNULL(@TempoSheetNo,'') +
            '" Advance Amount (' + CAST(@TempoSheetAdvance AS VARCHAR(30)) +
            ') should be less than or equal to Freight Amount (' +
            CAST(@TemFreightAmount AS VARCHAR(30)) + ').';

        THROW 50001, @ErrorMessage, 1;
    END;

    FETCH NEXT FROM temposheet_cursor INTO @TempoSheetRowId;
END;

CLOSE temposheet_cursor;
DEALLOCATE temposheet_cursor;
	--declare @temposheetrowid int,@Temfreightamount float,@temposheetadvance int,@AdvanceRowd int;
	--select @AdvanceRowd =row_id from TBL_CHRG_HEAD where chrg_code='@ADV';
	--select distinct @temposheetrowid=  row_id from TBL_TEMPOSHEET_HEAD where
	--ts_head2trip=@nRowId;
	--select @Temfreightamount=amount from TBL_TS_PURCHASE_CHARGES
	--where ts_purchase_chrg2chrg_head=@FreightRowId 
	--and ts_purchase_chrg2ts_head=@temposheetrowid;

	--select @temposheetadvance=amount from TBL_TS_PURCHASE_CHARGES
	--where ts_purchase_chrg2chrg_head=@FreightRowId 
	--and ts_purchase_chrg2ts_head=@temposheetrowid;

END
GO