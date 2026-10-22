

--  EXEC lgt_sp_getViewListForFuelRate   '','',268436333,268435552,'%'
 --  EXEC lgt_sp_getViewListForFuelRate   268436333,268435552,'%'


 if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getViewListForFuelRate') and type = 'P')
begin
   drop procedure lgt_sp_getViewListForFuelRate;
end
GO

CREATE PROCEDURE lgt_sp_getViewListForFuelRate 
(
    @sUmbrellaSearchText VARCHAR(30)
)
AS
BEGIN

    SELECT	
        FR.row_id, 
        ISNULL(ELM.name, '') AS [Fuel Type],
        ISNULL(FR.[month], '') AS [Month],  
        ISNULL(FR.[year], '') AS [Year],
        ISNULL(FR.rate, '') AS [Rate per litre]
    FROM dbo.TBL_FUEL_RATE FR
    LEFT JOIN TBL_APP_LIST_ELM ELM WITH (NOLOCK)
        ON ELM.row_id = FR.fuel_type2app_elm
    WHERE
        (
            @sUmbrellaSearchText IS NULL 
            OR LTRIM(RTRIM(@sUmbrellaSearchText)) = ''
            OR ELM.name LIKE '%' + LTRIM(RTRIM(@sUmbrellaSearchText)) + '%'
        )
    ORDER BY FR.row_id DESC;

    PRINT('Data fetched')

END
GO
