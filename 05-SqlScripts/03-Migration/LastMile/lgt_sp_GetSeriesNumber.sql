if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetSeriesNumber') and type = 'P')
begin
   drop procedure lgt_sp_GetSeriesNumber;
end

go

  
--DECLARE @get VARCHAR(20);      
      
--EXEC lgt_sp_GetSeriesNumber      
--  268435724,      
-- @get output      
      
--SELECT @get      
--lgt_sp_GetSeriesNumber                 
CREATE  PROCEDURE dbo.lgt_sp_GetSeriesNumber
    @LoginBrachID int,
    @SeriesNumber varchar(15) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @serlen int,
            @BranchWise varchar(20),
            @InvNum varchar(20);

    SELECT @serlen = TRY_CONVERT(int, def_value)
    FROM dbo.TBL_APP_CONFIG_VAR
    WHERE var_name = 'SERIES_LENGTH';

    SET @serlen = ISNULL(@serlen, 11);

    SELECT @BranchWise = def_value
    FROM dbo.TBL_APP_CONFIG_VAR
    WHERE var_name = 'BranchwiseInvoiceNumber';

    -- Preserve the documented default when the configuration row is absent.
    SET @BranchWise = ISNULL(NULLIF(LTRIM(RTRIM(@BranchWise)), ''), '0');

    IF @serlen <= 0 OR @serlen > 15
    BEGIN
        DECLARE @length_error varchar(500) = CONCAT(
            'Series Number generation failed: SERIES_LENGTH must be between 1 and 15. Current value=',
            @serlen, '.');
        THROW 50000, @length_error, 1;
    END;

    IF @BranchWise = '0'
    BEGIN
        DECLARE @des_row_id_central int,
                @centralCode varchar(20),
                @cntr int,
                @Ccntr int,
                @central_padding int;

        SELECT TOP (1)
               @des_row_id_central = row_id,
               @centralCode = name
        FROM dbo.TBL_APP_LIST_ELM
        WHERE elm_ref = 'CASHINVOICE';

        IF @des_row_id_central IS NULL OR NULLIF(LTRIM(RTRIM(@centralCode)), '') IS NULL
            THROW 50000, 'Series Number generation failed: CASHINVOICE app-list element/code is missing.', 1;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.TBL_NUM_SCH WITH (UPDLOCK, HOLDLOCK)
            WHERE src_tbl_id = 133
              AND des_row_id = @des_row_id_central
              AND des_tbl_id = 33
        )
        BEGIN
            DECLARE @new_row_id int;
            SELECT @new_row_id = ISNULL(MAX(row_id), 0) + 1
            FROM dbo.TBL_NUM_SCH WITH (UPDLOCK, HOLDLOCK);

            INSERT INTO dbo.TBL_NUM_SCH
                  (row_id, src_tbl_id, des_row_id, des_tbl_id, cntr)
            VALUES(@new_row_id, 133, @des_row_id_central, 33, 0);
        END;

        SELECT TOP (1) @cntr = ISNULL(cntr, 0)
        FROM dbo.TBL_NUM_SCH WITH (UPDLOCK, HOLDLOCK)
        WHERE src_tbl_id = 133
          AND des_row_id = @des_row_id_central
          AND des_tbl_id = 33;

        SET @Ccntr = ISNULL(@cntr, 0) + 1;
        SET @central_padding = @serlen - LEN(@centralCode) - LEN(CONVERT(varchar(20), @Ccntr));

        -- Once the counter exceeds the configured width, expand safely.
        SET @InvNum = @centralCode
                    + REPLICATE('0', CASE WHEN @central_padding > 0 THEN @central_padding ELSE 0 END)
                    + CONVERT(varchar(20), @Ccntr);

        IF LEN(@InvNum) > 15
        BEGIN
            DECLARE @central_error varchar(500) = CONCAT(
                'Series Number generation failed: central series exceeds 15 characters. Code=',
                @centralCode, ', counter=', @Ccntr, ', generated length=', LEN(@InvNum), '.');
            THROW 50000, @central_error, 1;
        END;

        UPDATE dbo.TBL_NUM_SCH
        SET cntr = @Ccntr
        WHERE src_tbl_id = 133
          AND des_row_id = @des_row_id_central
          AND des_tbl_id = 33;
    END
    ELSE
    BEGIN
        DECLARE @BranchCode varchar(3),
                @Bcntr int,
                @Bncntr int,
                @YearCode varchar(2),
                @branch_padding int;

        SELECT TOP (1) @BranchCode = RIGHT(ISNULL(NULLIF(LTRIM(RTRIM(branch_id)), ''), '000'), 3)
        FROM dbo.TBL_BRANCH
        WHERE row_id = @LoginBrachID;

        IF NULLIF(LTRIM(RTRIM(@BranchCode)), '') IS NULL
        BEGIN
            DECLARE @branch_error varchar(500) = CONCAT(
                'Series Number generation failed: branch code is missing for branch row_id=',
                @LoginBrachID, '.');
            THROW 50000, @branch_error, 1;
        END;

        SET @YearCode = RIGHT(CONVERT(varchar(4), YEAR(GETDATE())), 2);

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.TBL_NUM_SCH WITH (UPDLOCK, HOLDLOCK)
            WHERE src_tbl_id = 133
              AND des_row_id = @LoginBrachID
              AND des_tbl_id = 12
              AND rel_nm = 'vmaster2branch'
        )
        BEGIN
            DECLARE @new_row_id1 int;
            SELECT @new_row_id1 = ISNULL(MAX(row_id), 0) + 1
            FROM dbo.TBL_NUM_SCH WITH (UPDLOCK, HOLDLOCK);

            INSERT INTO dbo.TBL_NUM_SCH
                  (row_id, src_tbl_id, des_row_id, des_tbl_id, rel_nm, cntr)
            VALUES(@new_row_id1, 133, @LoginBrachID, 12, 'vmaster2branch', 0);
        END;

        SELECT TOP (1) @Bcntr = ISNULL(cntr, 0)
        FROM dbo.TBL_NUM_SCH WITH (UPDLOCK, HOLDLOCK)
        WHERE src_tbl_id = 133
          AND des_row_id = @LoginBrachID
          AND des_tbl_id = 12
          AND rel_nm = 'vmaster2branch';

        SET @Bncntr = ISNULL(@Bcntr, 0) + 1;
        SET @branch_padding = @serlen
                            - LEN(@YearCode)
                            - LEN(@BranchCode)
                            - LEN(CONVERT(varchar(20), @Bncntr));

        SET @InvNum = @YearCode + @BranchCode
                    + REPLICATE('0', CASE WHEN @branch_padding > 0 THEN @branch_padding ELSE 0 END)
                    + CONVERT(varchar(20), @Bncntr);

        IF LEN(@InvNum) > 15
        BEGIN
            DECLARE @overflow_error varchar(500) = CONCAT(
                'Series Number generation failed: branch series exceeds 15 characters. Branch row_id=',
                @LoginBrachID, ', branch code=', @BranchCode, ', year=', @YearCode,
                ', counter=', @Bncntr, ', SERIES_LENGTH=', @serlen,
                ', required length=', LEN(@YearCode) + LEN(@BranchCode) + LEN(CONVERT(varchar(20), @Bncntr)), '.');
            THROW 50000, @overflow_error, 1;
        END;

        UPDATE dbo.TBL_NUM_SCH
        SET cntr = @Bncntr
        WHERE src_tbl_id = 133
          AND des_row_id = @LoginBrachID
          AND des_tbl_id = 12
          AND rel_nm = 'vmaster2branch';
    END;

    IF NULLIF(LTRIM(RTRIM(@InvNum)), '') IS NULL
        THROW 50000, 'Series Number generation failed: generated value is NULL or blank.', 1;

    SET @SeriesNumber = @InvNum;

    IF EXISTS (SELECT 1 FROM dbo.TBL_VMASTER WHERE series_id = @SeriesNumber)
    BEGIN
        DECLARE @newValue varchar(50);
        EXEC dbo.lgt_sp_GetSeriesNumber_repair @LoginBrachID, @newValue OUTPUT;
        SET @SeriesNumber = @newValue;
    END;

    IF NULLIF(LTRIM(RTRIM(@SeriesNumber)), '') IS NULL
        THROW 50000, 'Series Number generation failed: duplicate-series repair returned NULL or blank.', 1;
END;
GO
