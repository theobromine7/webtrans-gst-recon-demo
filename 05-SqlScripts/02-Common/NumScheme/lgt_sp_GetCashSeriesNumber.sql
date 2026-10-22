SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_GetCashSeriesNumber
(
    @LoginBrachID int
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    /* Preserve the existing defaults even when the configuration rows do
       not exist. A SELECT from no rows does not apply ISNULL(), therefore
       these variables must be initialized before the lookup. */
    DECLARE
        @serlen       int = 11,
        @BranchWise   varchar(20) = '0',
        @InvNum       varchar(50),
        @schemeRowId  int,
        @counter      int,
        @numberLength int;

    SELECT TOP (1)
        @serlen = ISNULL(TRY_CONVERT(int,NULLIF(LTRIM(RTRIM(def_value)),'')),11)
    FROM dbo.TBL_APP_CONFIG_VAR
    WHERE var_name = 'SERIES_LENGTH';

    SELECT TOP (1)
        @BranchWise = ISNULL(NULLIF(LTRIM(RTRIM(def_value)),''),'0')
    FROM dbo.TBL_APP_CONFIG_VAR
    WHERE var_name = 'BranchwiseInvoiceNumber';

    SET @serlen = ISNULL(NULLIF(@serlen,0),11);
    SET @BranchWise = ISNULL(NULLIF(LTRIM(RTRIM(@BranchWise)),''),'0');

    DECLARE @ownTransaction bit = 0;
    IF @@TRANCOUNT = 0
    BEGIN
        BEGIN TRANSACTION;
        SET @ownTransaction = 1;
    END;

    BEGIN TRY
        IF @BranchWise = '0'
        BEGIN
            DECLARE @centralElementId int,
                    @centralCode varchar(20);

            SELECT TOP (1)
                @centralElementId = row_id,
                @centralCode = LTRIM(RTRIM(name))
            FROM dbo.TBL_APP_LIST_ELM
            WHERE elm_ref = 'CASHINVOICE'
            ORDER BY row_id;

            IF ISNULL(@centralElementId,0) = 0
               OR NULLIF(@centralCode,'') IS NULL
                THROW 51501, 'CASHINVOICE app-list element/code is missing.', 1;

            SET @numberLength = @serlen - LEN(@centralCode);
            IF @numberLength < 1
                THROW 51502, 'SERIES_LENGTH is too small for the CASHINVOICE code.', 1;

            SELECT TOP (1)
                @schemeRowId = row_id,
                @counter = ISNULL(cntr,0)
            FROM dbo.TBL_NUM_SCH WITH (UPDLOCK,HOLDLOCK)
            WHERE src_tbl_id = 133
              AND des_row_id = @centralElementId
              AND des_tbl_id = 33
              AND rel_nm = 'vmaster2branch'
            ORDER BY row_id;

            IF @schemeRowId IS NULL
            BEGIN
                SELECT @schemeRowId = ISNULL(MAX(row_id),0) + 1
                FROM dbo.TBL_NUM_SCH WITH (UPDLOCK,HOLDLOCK);

                INSERT INTO dbo.TBL_NUM_SCH
                    (row_id,src_tbl_id,des_row_id,des_tbl_id,cntr,rel_nm)
                VALUES
                    (@schemeRowId,133,@centralElementId,33,0,'vmaster2branch');

                SET @counter = 0;
            END;

            SET @counter = ISNULL(@counter,0) + 1;
            SET @InvNum = @centralCode
                        + REPLICATE('0',@numberLength-LEN(@counter))
                        + CONVERT(varchar(20),@counter);

            WHILE EXISTS
                  (SELECT 1 FROM dbo.TBL_VMASTER WHERE series_id = @InvNum)
            BEGIN
                SET @counter += 1;
                SET @InvNum = @centralCode
                            + REPLICATE('0',@numberLength-LEN(@counter))
                            + CONVERT(varchar(20),@counter);
            END;

            UPDATE dbo.TBL_NUM_SCH
               SET cntr = @counter
             WHERE row_id = @schemeRowId;
        END
        ELSE
        BEGIN
            DECLARE @BranchCode varchar(20);

            SELECT TOP (1) @BranchCode = LTRIM(RTRIM(branch_id))
            FROM dbo.TBL_BRANCH
            WHERE row_id = @LoginBrachID;

            IF NULLIF(@BranchCode,'') IS NULL
                THROW 51503, 'Branch code is missing for cash-series generation.', 1;

            SET @numberLength = @serlen - LEN(@BranchCode);
            IF @numberLength < 1
                THROW 51504, 'SERIES_LENGTH is too small for the branch code.', 1;

            SET @schemeRowId = NULL;
            SET @counter = NULL;

            SELECT TOP (1)
                @schemeRowId = row_id,
                @counter = ISNULL(cntr,0)
            FROM dbo.TBL_NUM_SCH WITH (UPDLOCK,HOLDLOCK)
            WHERE src_tbl_id = 133
              AND des_row_id = @LoginBrachID
              AND des_tbl_id = 12
              AND rel_nm = 'vmaster2branch'
            ORDER BY row_id;

            IF @schemeRowId IS NULL
            BEGIN
                SELECT @schemeRowId = ISNULL(MAX(row_id),0) + 1
                FROM dbo.TBL_NUM_SCH WITH (UPDLOCK,HOLDLOCK);

                INSERT INTO dbo.TBL_NUM_SCH
                    (row_id,src_tbl_id,des_row_id,des_tbl_id,cntr,rel_nm)
                VALUES
                    (@schemeRowId,133,@LoginBrachID,12,0,'vmaster2branch');

                SET @counter = 0;
            END;

            SET @counter = ISNULL(@counter,0) + 1;
            SET @InvNum = @BranchCode
                        + REPLICATE('0',@numberLength-LEN(@counter))
                        + CONVERT(varchar(20),@counter);

            WHILE EXISTS
                  (SELECT 1 FROM dbo.TBL_VMASTER WHERE series_id = @InvNum)
            BEGIN
                SET @counter += 1;
                SET @InvNum = @BranchCode
                            + REPLICATE('0',@numberLength-LEN(@counter))
                            + CONVERT(varchar(20),@counter);
            END;

            UPDATE dbo.TBL_NUM_SCH
               SET cntr = @counter
             WHERE row_id = @schemeRowId;
        END;

        IF NULLIF(LTRIM(RTRIM(@InvNum)),'') IS NULL
            THROW 51505, 'Cash series number generation failed.', 1;

        SELECT @InvNum AS InvoiceNumber;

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
