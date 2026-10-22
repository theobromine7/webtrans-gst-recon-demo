if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetSeriesNumber_CorporateCustomer') and type = 'P')
begin
 drop procedure lgt_sp_GetSeriesNumber_CorporateCustomer;
end
go
-- lgt_sp_GetSeriesNumber_CorporateCustomer '',''
Create PROCEDURE lgt_sp_GetSeriesNumber_CorporateCustomer
(
    @LoginBranchID INT,
    @SeriesNumber VARCHAR(20) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Prefix VARCHAR(5) = 'BDC';


    DECLARE @LastNumber INT;

    SELECT @LastNumber = 
        ISNULL(MAX(CAST(SUBSTRING(bus_cust_id, 4, LEN(bus_cust_id)) AS INT)), 0)
    FROM TBL_BUS_CUST
    WHERE bus_cust_id LIKE @Prefix + '%';


    SET @LastNumber = @LastNumber + 1;

    SET @SeriesNumber = @Prefix + RIGHT('000' + CAST(@LastNumber AS VARCHAR), 3);

    PRINT 'Generated Corporate Customer Code: ' + @SeriesNumber;
END
GO