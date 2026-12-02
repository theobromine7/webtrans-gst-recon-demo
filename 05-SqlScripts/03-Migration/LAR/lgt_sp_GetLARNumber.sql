if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetLARNumber') and type = 'P')
begin
   drop procedure lgt_sp_GetLARNumber;
end

go

          
      
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

/*
    Corrected LAR number-generation procedure.

    Relevant fixes:
    1. Missing BranchwiseInvoiceNumber defaults to branch-wise generation.
    2. Branch prefix uses TBL_BRANCH.branch_id directly (for example, FTL),
       instead of adding the hard-coded '26' prefix.
    3. New number-series rows start with cntr = 0.
    4. Invalid/missing setup produces a clear error instead of a NULL number.

    For FTL BRANCH (branch_id = FTL), SERIES_LENGTH = 5 and current cntr = 2,
    the next generated number will be FTL03.
*/
CREATE PROCEDURE [dbo].[lgt_sp_GetLARNumber]
    @LoginBrachID INT,
    @LARNumber VARCHAR(15) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @serlen INT = 11,
        @BranchWise VARCHAR(20) = '1',
        @InvNum VARCHAR(20),
        @tableId INT = 119;

    SELECT TOP (1)
        @serlen = COALESCE(TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(def_value)), '')), @serlen)
    FROM dbo.TBL_APP_CONFIG_VAR WITH (NOLOCK)
    WHERE var_name = 'SERIES_LENGTH';

    SELECT TOP (1)
        @BranchWise = COALESCE(NULLIF(LTRIM(RTRIM(def_value)), ''), @BranchWise)
    FROM dbo.TBL_APP_CONFIG_VAR WITH (NOLOCK)
    WHERE var_name = 'BranchwiseInvoiceNumber';

    IF @BranchWise = '0'
    BEGIN
        DECLARE
            @des_row_id_central INT,
            @centralCode VARCHAR(20),
            @cntr INT,
            @Ccntr INT,
            @nsrln INT;

        SELECT TOP (1)
            @des_row_id_central = row_id,
            @centralCode = NULLIF(LTRIM(RTRIM(name)), '')
        FROM dbo.TBL_APP_LIST_ELM WITH (NOLOCK)
        WHERE elm_ref = 'LAR';

        IF @des_row_id_central IS NULL OR @centralCode IS NULL
        BEGIN
            RAISERROR('LAR central series configuration is missing in TBL_APP_LIST_ELM (elm_ref = LAR).', 16, 1);
            RETURN;
        END;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.TBL_NUM_SCH WITH (NOLOCK)
            WHERE src_tbl_id = @tableId
              AND des_row_id = @des_row_id_central
              AND des_tbl_id = 33
        )
        BEGIN
            DECLARE @new_row_id INT;

            SELECT @new_row_id = ISNULL(MAX(row_id), 0) + 1
            FROM dbo.TBL_NUM_SCH;

            INSERT INTO dbo.TBL_NUM_SCH
            (
                row_id,
                src_tbl_id,
                des_row_id,
                des_tbl_id,
                cntr
            )
            VALUES
            (
                @new_row_id,
                @tableId,
                @des_row_id_central,
                33,
                0
            );
        END;

        SELECT TOP (1)
            @cntr = ISNULL(cntr, 0)
        FROM dbo.TBL_NUM_SCH WITH (UPDLOCK, HOLDLOCK)
        WHERE src_tbl_id = @tableId
          AND des_row_id = @des_row_id_central
          AND des_tbl_id = 33;

        SET @Ccntr = @cntr + 1;
        SET @nsrln = @serlen - LEN(@centralCode);

        IF @nsrln < LEN(CONVERT(VARCHAR(20), @Ccntr))
        BEGIN
            RAISERROR('SERIES_LENGTH is too short for the configured LAR central prefix and next counter.', 16, 1);
            RETURN;
        END;

        SET @InvNum = @centralCode
                    + REPLICATE('0', @nsrln - LEN(CONVERT(VARCHAR(20), @Ccntr)))
                    + CONVERT(VARCHAR(20), @Ccntr);

        UPDATE dbo.TBL_NUM_SCH
        SET cntr = @Ccntr
        WHERE src_tbl_id = @tableId
          AND des_row_id = @des_row_id_central
          AND des_tbl_id = 33;
    END;
    ELSE
    BEGIN
        DECLARE
            @BranchCode VARCHAR(20),
            @Bcntr INT,
            @Bncntr INT,
            @nsrln1 INT;

        SELECT TOP (1)
            @BranchCode = NULLIF(LTRIM(RTRIM(branch_id)), '')
        FROM dbo.TBL_BRANCH WITH (NOLOCK)
        WHERE row_id = @LoginBrachID;

        IF @BranchCode IS NULL
        BEGIN
            RAISERROR('Branch code is missing for the supplied Login Branch ID.', 16, 1);
            RETURN;
        END;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.TBL_NUM_SCH WITH (NOLOCK)
            WHERE src_tbl_id = @tableId
              AND des_row_id = @LoginBrachID
              AND des_tbl_id = 12
        )
        BEGIN
            DECLARE @new_row_id1 INT;

            SELECT @new_row_id1 = ISNULL(MAX(row_id), 0) + 1
            FROM dbo.TBL_NUM_SCH;

            INSERT INTO dbo.TBL_NUM_SCH
            (
                row_id,
                src_tbl_id,
                des_row_id,
                des_tbl_id,
                cntr
            )
            VALUES
            (
                @new_row_id1,
                @tableId,
                @LoginBrachID,
                12,
                0
            );
        END;

        SELECT TOP (1)
            @Bcntr = ISNULL(cntr, 0)
        FROM dbo.TBL_NUM_SCH WITH (UPDLOCK, HOLDLOCK)
        WHERE src_tbl_id = @tableId
          AND des_row_id = @LoginBrachID
          AND des_tbl_id = 12;

        SET @Bncntr = @Bcntr + 1;
        SET @nsrln1 = @serlen - LEN(@BranchCode);

        IF @nsrln1 < LEN(CONVERT(VARCHAR(20), @Bncntr))
        BEGIN
            RAISERROR('SERIES_LENGTH is too short for the branch code and next LAR counter.', 16, 1);
            RETURN;
        END;

        SET @InvNum = @BranchCode
                    + REPLICATE('0', @nsrln1 - LEN(CONVERT(VARCHAR(20), @Bncntr)))
                    + CONVERT(VARCHAR(20), @Bncntr);

        UPDATE dbo.TBL_NUM_SCH
        SET cntr = @Bncntr
        WHERE src_tbl_id = @tableId
          AND des_row_id = @LoginBrachID
          AND des_tbl_id = 12;
    END;

    SET @LARNumber = @InvNum;
END;
GO

