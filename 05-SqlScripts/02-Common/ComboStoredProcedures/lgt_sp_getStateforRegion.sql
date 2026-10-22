if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getStateforRegion' and type = 'P')
begin
   drop procedure lgt_sp_getStateforRegion;
end

go
--lgt_sp_getStateforRegion 200,'%','%','','','',1879177058
CREATE PROCEDURE lgt_sp_getStateforRegion   
(
    @nTopRows INT,
    @sUserSearchText VARCHAR(30) = '%',  
    @sUmbrellaSearchText VARCHAR(30) = '',   
    @sExcludeRowIds VARCHAR(2000) = NULL,   
    @sLoginBranchRowId INT = 0 , 
    @ExcludeCode VARCHAR(MAX) = '',
    @CustomerRowId INT = 0
	,@Excludestate varchar(max)
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (@nTopRows)
        st.row_id     AS Code,
        st.state_name AS Text
    FROM TBL_STATE st
    WHERE
      (
            @CustomerRowId = 0
            OR NOT EXISTS (
                SELECT 1
                FROM TBL_REGION_DETAILS rd
                INNER JOIN TBL_REGION_HEAD rh
                    ON rh.row_id = rd.region_id2region_head
                WHERE rh.customer2bus_cust = @CustomerRowId
                  AND rd.state2State = st.row_id
            )
        )

       
        AND (
            ISNULL(@ExcludeCode, '') = ''
            OR st.row_id NOT IN (
                SELECT TRY_CAST(items AS INT)
                FROM dbo.Split_01(@ExcludeCode, ',')
                WHERE ISNUMERIC(items) = 1
            )
        )

       
        AND (
         
          st.state_name LIKE @sUserSearchText
        )
AND (
    ISNULL(@Excludestate, '') = ''
    OR st.row_id NOT IN (
        SELECT TRY_CAST(items AS INT)
        FROM dbo.Split_01_01(@Excludestate, ',')
        WHERE ISNUMERIC(items) = 1
    )
)

    ORDER BY st.row_id DESC;
END;
GO




