if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectCityforCityZoneUser' and type = 'P')
begin
   drop procedure lgt_sp_SelectCityforCityZoneUser;
end

go
-- lgt_sp_SelectCityforCityZoneUser   200,'%','%','','','',1879177064
CREATE PROCEDURE lgt_sp_SelectCityforCityZoneUser
(
    @nTopRows              INT,
    @sUserSearchText       VARCHAR(30)  = '%',
    @sUmbrellaSearchText   VARCHAR(30)  = '',
    @sExcludeRowIds        VARCHAR(2000),
    @sLoginBranchRowId     INT           = 0,
    @ExcludeCode           VARCHAR(MAX)  = '',
	@CustomerRowId INT = 0,
	@Excludestate varchar(max)
)
AS
BEGIN 
    SET NOCOUNT ON;

    SELECT TOP (@nTopRows)
          row_id     AS Code,
		  city_name  AS Text

    FROM TBL_CITY ct
    
        WHERE
      (
            @CustomerRowId = 0
            OR NOT EXISTS (
                SELECT 1
                FROM tbl_city_zone_details cd
                INNER JOIN tbl_city_zone_head ch
                    ON ch.row_id = cd.city_zone2city_zone_head
                WHERE ch.customer2bus_cust = @CustomerRowId
                  AND cd.city2city =ct.row_id
            )
        )

       
        AND (
            ISNULL(@ExcludeCode, '') = ''
            OR ct.row_id NOT IN (
                SELECT TRY_CAST(items AS INT)
                FROM dbo.Split_01(@ExcludeCode, ',')
                WHERE ISNUMERIC(items) = 1
            )
        )

       
        AND (
         
          ct.city_name LIKE @sUserSearchText
        )
		AND (
    ISNULL(@Excludestate, '') = ''
    OR ct.row_id NOT IN (
        SELECT TRY_CAST(items AS INT)
        FROM dbo.Split_01(@Excludestate, ',')
        WHERE ISNUMERIC(items) = 1
    )
)

    ORDER BY ct.row_id DESC;
END;
GO


