IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_GetSeriesNumber_AdditionalCharges' AND type = 'P')
BEGIN
    DROP Procedure lgt_sp_GetSeriesNumber_AdditionalCharges;
END
GO
Create Procedure lgt_sp_GetSeriesNumber_AdditionalCharges(
    @LoginBrachID INT,
    @SeriesNumber VARCHAR(50) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    --------------------------------------------------------
    -- Fixed Prefix
    --------------------------------------------------------
    DECLARE @Prefix VARCHAR(5) = 'AC';

    --------------------------------------------------------
    -- Year Code (last 2 digits)
    --------------------------------------------------------
    DECLARE @YearCode VARCHAR(2) = RIGHT(CAST(YEAR(GETDATE()) AS VARCHAR(4)), 2);

    --------------------------------------------------------
    -- Time-based unique sequence (HHMMSS)
    --------------------------------------------------------
    DECLARE @TimeCode VARCHAR(6) = 
        RIGHT('0' + CAST(DATEPART(HOUR, GETDATE()) AS VARCHAR), 2) +
        RIGHT('0' + CAST(DATEPART(MINUTE, GETDATE()) AS VARCHAR), 2) +
        RIGHT('0' + CAST(DATEPART(SECOND, GETDATE()) AS VARCHAR), 2);

    --------------------------------------------------------
    -- Random 3-digit number to avoid duplicates
    --------------------------------------------------------
    DECLARE @Rnd VARCHAR(3) = RIGHT('00' + CAST(ABS(CHECKSUM(NEWID())) % 999 AS VARCHAR), 3);

    --------------------------------------------------------
    -- Final Doc No
    --------------------------------------------------------
    SET @SeriesNumber = @Prefix + @YearCode + @TimeCode + @Rnd;

    PRINT 'Generated Additional Charges Doc No: ' + @SeriesNumber;
END
GO
