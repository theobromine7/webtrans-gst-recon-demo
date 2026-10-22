if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetSeriesNumber_VendorMaster') and type = 'P')
begin
 drop procedure lgt_sp_GetSeriesNumber_VendorMaster;
end
go

Create PROCEDURE lgt_sp_GetSeriesNumber_VendorMaster
(
    @LoginBranchID INT,
    @VendorTypeCode VARCHAR(20),
    @SeriesNumber VARCHAR(20) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Prefix VARCHAR(5);

    -- Prefix Logic
    IF @VendorTypeCode = '268435514' 
        SET @Prefix = 'BDV';
    ELSE IF @VendorTypeCode = '268435669' 
        SET @Prefix = 'BD';
    ELSE
        SET @Prefix = 'BD';

    DECLARE @LastNumber INT;

    SELECT @LastNumber =
        ISNULL(MAX(TRY_CAST(SUBSTRING(user_def_id, LEN(@Prefix)+1, LEN(user_def_id)) AS INT)), 0)
    FROM TBL_BUS_CUST
    WHERE user_def_id LIKE @Prefix + '%';

    SET @LastNumber = @LastNumber + 1;

    SET @SeriesNumber = @Prefix + RIGHT('000' + CAST(@LastNumber AS VARCHAR), 3);

END
GO