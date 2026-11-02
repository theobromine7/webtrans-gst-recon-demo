SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_GetSeriesNumber
    @LoginBrachID int,
    @SeriesNumber varchar(15) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @SeriesNumber = NULL;

    DECLARE
        @serlen int = 11,
        @BranchWise varchar(20) = '0',
        @InvNum varchar(50),
        @schemeRowId int,
        @counter int,
        @numberLength int,
        @ownTransaction bit = 0;

    SELECT TOP (1)
        @serlen = ISNULL
        (
            TRY_CONVERT(int, NULLIF(LTRIM(RTRIM(def_value)), '')),
            11
        )
    FROM dbo.TBL_APP_CONFIG_VAR
    WHERE var_name = 'SERIES_LENGTH';

    SELECT TOP (1)
        @BranchWise = ISNULL
        (
            NULLIF(LTRIM(RTRIM(def_value)), ''),
            '0'
        )
    FROM dbo.TBL_APP_CONFIG_VAR
    WHERE var_name = 'BranchwiseInvoiceNumber';

    SET @serlen = ISNULL(NULLIF(@serlen, 0), 11);
    SET @BranchWise = ISNULL(NULLIF(LTRIM(RTRIM(@BranchWise)), ''), '0');

    IF @serlen < 1 OR @serlen > 15
    BEGIN
        DECLARE @lengthError varchar(500) = CONCAT
        (
            'Series Number generation failed: SERIES_LENGTH must be between 1 and 15. Current value=',
            @serlen,
            '.'
        );
        THROW 50000, @lengthError, 1;
    END;

    IF @@TRANCOUNT = 0
    BEGIN
        BEGIN TRANSACTION;
        SET @ownTransaction = 1;
    END;

    BEGIN TRY
        IF @BranchWise = '0'
        BEGIN
            DECLARE
                @centralElementId int,
                @centralCode varchar(20);

            SELECT TOP (1)
                @centralElementId = row_id,
                @centralCode = LTRIM(RTRIM(name))
            FROM dbo.TBL_APP_LIST_ELM
            WHERE elm_ref = 'CASHINVOICE'
            ORDER BY row_id;

            IF ISNULL(@centralElementId, 0) = 0
               OR NULLIF(@centralCode, '') IS NULL
                THROW 50000, 'Series Number generation failed: CASHINVOICE app-list element/code is missing.', 1;

            SET @numberLength = @serlen - LEN(@centralCode);

            IF @numberLength < 1
                THROW 50000, 'Series Number generation failed: SERIES_LENGTH is too small for the CASHINVOICE code.', 1;

            SELECT TOP (1)
                @schemeRowId = row_id,
                @counter = ISNULL(cntr, 0)
            FROM dbo.TBL_NUM_SCH WITH (UPDLOCK, HOLDLOCK)
            WHERE src_tbl_id = 133
              AND des_row_id = @centralElementId
              AND des_tbl_id = 33
              AND rel_nm = 'vmaster2branch'
            ORDER BY row_id DESC;

            IF @schemeRowId IS NULL
            BEGIN
                SELECT @schemeRowId = ISNULL(MAX(row_id), 0) + 1
                FROM dbo.TBL_NUM_SCH WITH (UPDLOCK, HOLDLOCK);

                INSERT INTO dbo.TBL_NUM_SCH
                (
                    row_id,
                    src_tbl_id,
                    des_row_id,
                    des_tbl_id,
                    cntr,
                    rel_nm
                )
                VALUES
                (
                    @schemeRowId,
                    133,
                    @centralElementId,
                    33,
                    0,
                    'vmaster2branch'
                );

                SET @counter = 0;
            END;

            SET @counter = ISNULL(@counter, 0) + 1;

            WHILE 1 = 1
            BEGIN
                SET @InvNum =
                    @centralCode
                    + REPLICATE
                      (
                          '0',
                          CASE
                              WHEN @numberLength - LEN(CONVERT(varchar(20), @counter)) > 0
                              THEN @numberLength - LEN(CONVERT(varchar(20), @counter))
                              ELSE 0
                          END
                      )
                    + CONVERT(varchar(20), @counter);

                IF LEN(@InvNum) > 15
                BEGIN
                    DECLARE @centralOverflowError varchar(500) = CONCAT
                    (
                        'Series Number generation failed: central series exceeds 15 characters. Code=',
                        @centralCode,
                        ', counter=',
                        @counter,
                        ', generated length=',
                        LEN(@InvNum),
                        '.'
                    );
                    THROW 50000, @centralOverflowError, 1;
                END;

                IF NOT EXISTS
                (
                    SELECT 1
                    FROM dbo.TBL_VMASTER
                    WHERE series_id = @InvNum
                )
                    BREAK;

                SET @counter = @counter + 1;
            END;

            UPDATE dbo.TBL_NUM_SCH
            SET cntr = @counter
            WHERE row_id = @schemeRowId;
        END
        ELSE
        BEGIN
            DECLARE
                @BranchCode varchar(20),
                @YearCode varchar(2);

            SELECT TOP (1)
                @BranchCode = RIGHT
                (
                    ISNULL(NULLIF(LTRIM(RTRIM(branch_id)), ''), '000'),
                    3
                )
            FROM dbo.TBL_BRANCH
            WHERE row_id = @LoginBrachID;

            IF NULLIF(LTRIM(RTRIM(@BranchCode)), '') IS NULL
            BEGIN
                DECLARE @branchError varchar(500) = CONCAT
                (
                    'Series Number generation failed: branch code is missing for branch row_id=',
                    @LoginBrachID,
                    '.'
                );
                THROW 50000, @branchError, 1;
            END;

            SET @YearCode = RIGHT(CONVERT(varchar(4), YEAR(GETDATE())), 2);
            SET @numberLength = @serlen - LEN(@YearCode) - LEN(@BranchCode);

            IF @numberLength < 1
                THROW 50000, 'Series Number generation failed: SERIES_LENGTH is too small for the year and branch code.', 1;

            SET @schemeRowId = NULL;
            SET @counter = NULL;

            SELECT TOP (1)
                @schemeRowId = row_id,
                @counter = ISNULL(cntr, 0)
            FROM dbo.TBL_NUM_SCH WITH (UPDLOCK, HOLDLOCK)
            WHERE src_tbl_id = 133
              AND des_row_id = @LoginBrachID
              AND des_tbl_id = 12
              AND rel_nm = 'vmaster2branch'
            ORDER BY row_id DESC;

            IF @schemeRowId IS NULL
            BEGIN
                SELECT @schemeRowId = ISNULL(MAX(row_id), 0) + 1
                FROM dbo.TBL_NUM_SCH WITH (UPDLOCK, HOLDLOCK);

                INSERT INTO dbo.TBL_NUM_SCH
                (
                    row_id,
                    src_tbl_id,
                    des_row_id,
                    des_tbl_id,
                    cntr,
                    rel_nm
                )
                VALUES
                (
                    @schemeRowId,
                    133,
                    @LoginBrachID,
                    12,
                    0,
                    'vmaster2branch'
                );

                SET @counter = 0;
            END;

            SET @counter = ISNULL(@counter, 0) + 1;

            WHILE 1 = 1
            BEGIN
                SET @InvNum =
                    @YearCode
                    + @BranchCode
                    + REPLICATE
                      (
                          '0',
                          CASE
                              WHEN @numberLength - LEN(CONVERT(varchar(20), @counter)) > 0
                              THEN @numberLength - LEN(CONVERT(varchar(20), @counter))
                              ELSE 0
                          END
                      )
                    + CONVERT(varchar(20), @counter);

                IF LEN(@InvNum) > 15
                BEGIN
                    DECLARE @branchOverflowError varchar(500) = CONCAT
                    (
                        'Series Number generation failed: branch series exceeds 15 characters. Branch row_id=',
                        @LoginBrachID,
                        ', branch code=',
                        @BranchCode,
                        ', year=',
                        @YearCode,
                        ', counter=',
                        @counter,
                        ', generated length=',
                        LEN(@InvNum),
                        '.'
                    );
                    THROW 50000, @branchOverflowError, 1;
                END;

                IF NOT EXISTS
                (
                    SELECT 1
                    FROM dbo.TBL_VMASTER
                    WHERE series_id = @InvNum
                )
                    BREAK;

                SET @counter = @counter + 1;
            END;

            UPDATE dbo.TBL_NUM_SCH
            SET cntr = @counter
            WHERE row_id = @schemeRowId;
        END;

        IF NULLIF(LTRIM(RTRIM(@InvNum)), '') IS NULL
            THROW 50000, 'Series Number generation failed: generated value is NULL or blank.', 1;

        SET @SeriesNumber = CONVERT(varchar(15), @InvNum);

        IF @ownTransaction = 1
            COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @ownTransaction = 1 AND XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO
