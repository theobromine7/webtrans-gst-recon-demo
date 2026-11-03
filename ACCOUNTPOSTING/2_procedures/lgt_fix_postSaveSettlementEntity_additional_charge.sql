SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ProcedureName sysname = N'dbo.lgt_sp_postSaveSettlementEntity';
DECLARE @Definition nvarchar(max) = OBJECT_DEFINITION(OBJECT_ID(@ProcedureName));

IF @Definition IS NULL
    THROW 51200, 'dbo.lgt_sp_postSaveSettlementEntity was not found or its definition is unavailable.', 1;

DECLARE @Marker nvarchar(100) = N'-- additional amount logic start';
DECLARE @BlockStart int = CHARINDEX(@Marker, @Definition);
DECLARE @BlockEnd int = CHARINDEX(@Marker, @Definition, @BlockStart + LEN(@Marker));

IF @BlockStart = 0 OR @BlockEnd = 0
    THROW 51201, 'The expected additional-charge block markers were not found twice. Nothing changed.', 1;

DECLARE @NewBlock nvarchar(max) = N'-- additional amount logic start
        DECLARE @challenheadRowId INT;
        DECLARE @ADCHeadId INT;
        DECLARE @rowId_challen_chargesale INT;
        DECLARE @AdditionalCharge DECIMAL(19,4);

        SELECT TOP (1) @ADCHeadId = row_id
        FROM dbo.TBL_CHRG_HEAD
        WHERE chrg_code = ''@ADC''
        ORDER BY row_id;

        IF ISNULL(@ADCHeadId, 0) = 0
            THROW 51202, ''Charge head @ADC was not found.'', 1;

        DECLARE additional_charge_cursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT sd.challen2challen_head,
                   CONVERT(DECIMAL(19,4), sd.additionalcharge)
            FROM dbo.TBL_settlement_detail AS sd
            WHERE sd.set_for2st_head = @settHead
              AND sd.challen2challen_head IS NOT NULL
              AND ISNULL(sd.additionalcharge, 0) <> 0
            ORDER BY sd.row_id;

        OPEN additional_charge_cursor;
        FETCH NEXT FROM additional_charge_cursor
            INTO @challenheadRowId, @AdditionalCharge;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF EXISTS
            (
                SELECT 1
                FROM dbo.TBL_CHALLEN_CHARGES_SALES
                WHERE chal_for2chal_head = @challenheadRowId
                  AND chal_charges2charg_head = @ADCHeadId
            )
            BEGIN
                UPDATE dbo.TBL_CHALLEN_CHARGES_SALES
                SET charges_amount = @AdditionalCharge,
                    updatedate = GETDATE()
                WHERE chal_for2chal_head = @challenheadRowId
                  AND chal_charges2charg_head = @ADCHeadId;
            END
            ELSE
            BEGIN
                SELECT @rowId_challen_chargesale =
                    NEXT VALUE FOR dbo.seq_CHALLEN_CHARGES_SALES;

                INSERT INTO dbo.TBL_CHALLEN_CHARGES_SALES
                (
                    row_id,
                    chal_for2chal_head,
                    chal_charges2charg_head,
                    charges_amount,
                    _f_row_id,
                    _f_obj_id,
                    createdate,
                    chal_for2challr_head,
                    chal_chrg_bp2app_elm
                )
                SELECT TOP (1)
                    @rowId_challen_chargesale,
                    @challenheadRowId,
                    @ADCHeadId,
                    @AdditionalCharge,
                    ccs._f_row_id,
                    ccs._f_obj_id,
                    GETDATE(),
                    ccs.chal_for2challr_head,
                    ccs.chal_chrg_bp2app_elm
                FROM dbo.TBL_CHALLEN_CHARGES_SALES AS ccs
                WHERE ccs.chal_for2chal_head = @challenheadRowId
                ORDER BY ccs.row_id;

                IF @@ROWCOUNT = 0
                    THROW 51203, ''Cannot create @ADC charge because the challan has no charge-template row.'', 1;
            END;

            FETCH NEXT FROM additional_charge_cursor
                INTO @challenheadRowId, @AdditionalCharge;
        END;

        CLOSE additional_charge_cursor;
        DEALLOCATE additional_charge_cursor;

        -- additional amount logic end
        ';

SET @Definition = STUFF(
    @Definition,
    @BlockStart,
    @BlockEnd - @BlockStart,
    @NewBlock
);

DECLARE @CreatePosition int = CHARINDEX(N'CREATE proc', @Definition);
IF @CreatePosition = 0
    SET @CreatePosition = CHARINDEX(N'CREATE PROCEDURE', @Definition);

IF @CreatePosition = 0
    THROW 51204, 'CREATE PROCEDURE header was not found. Nothing changed.', 1;

IF SUBSTRING(@Definition, @CreatePosition, LEN(N'CREATE PROCEDURE')) = N'CREATE PROCEDURE'
    SET @Definition = STUFF(@Definition, @CreatePosition, LEN(N'CREATE PROCEDURE'), N'ALTER PROCEDURE');
ELSE
    SET @Definition = STUFF(@Definition, @CreatePosition, LEN(N'CREATE proc'), N'ALTER proc');

EXEC sys.sp_executesql @Definition;

SELECT
    OBJECT_SCHEMA_NAME(OBJECT_ID(@ProcedureName)) AS procedure_schema,
    OBJECT_NAME(OBJECT_ID(@ProcedureName)) AS procedure_name,
    CAST('ADDITIONAL CHARGE BLOCK UPDATED' AS varchar(100)) AS result;
