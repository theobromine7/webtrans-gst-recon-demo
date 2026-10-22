IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectLocationForUser') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectLocationForUser;
END;
GO  

--                   lgt_sp_SelectLocationForUser  5,'','','', 0

-- lgt_sp_SelectLocationForUser 2000,'%%','%%',0
CREATE PROCEDURE [dbo].[lgt_sp_SelectLocationForUser]        
(                      
    @nTopRows INT =2000,                          
    @sUserSearchText VARCHAR(30) = '%',                          
    @sUmbrellaSearchText VARCHAR(30) = '',                          
    @sExcludeRowIds VARCHAR(2000) = NULL,                     
    @sLoginBranchRowId INT = 0                   
)      
AS                          
BEGIN                          
    SET NOCOUNT ON;      
    
    BEGIN TRY    
        DECLARE @sErrMsg NVARCHAR(1000),   
                @nErrServ SMALLINT,   
                @nErrState SMALLINT,   
                @sCustomErrMsg VARCHAR(255) = '';                  
    
        -- Ensure wildcard search    
        SET @sUserSearchText = @sUserSearchText + '%';        
  
        -- Common Table Expression (CTE) for Unique Locations  
        WITH UniqueLocations AS   
        (  
            SELECT   
                lc.row_id AS Code,         
                lc.location AS Text,    
                bcust.row_id AS CustomerNameCode,    
                ISNULL(bcust.cust_name, '') AS CustomerNameText,  
                ROW_NUMBER() OVER (PARTITION BY lc.row_id ORDER BY bcust.row_id) AS rn    
                -- Ensures only one record per unique location  
            FROM tbl_location lc    
            left JOIN tbl_user_location usrloc   
                ON lc.row_id = usrloc.loation2location    
            --LEFT JOIN TBL_ADDRESS addrs   
            --    ON addrs.row_id = lc.location_address2address    
            LEFT JOIN TBL_BUS_CUST bcust   
                ON bcust.row_id = lc.billing_party    
            WHERE lc.location LIKE @sUserSearchText    
        )  
		 
        SELECT TOP (@nTopRows)    
            Code,   
            Text,   
            CustomerNameCode,   
            CustomerNameText  
        FROM UniqueLocations  
        WHERE rn = 1  
        ORDER BY Text;         
    
    END TRY                          
    BEGIN CATCH                           
        -- Handle errors    
        SELECT    
            @sErrMsg = ERROR_MESSAGE(),   
            @nErrServ = ERROR_SEVERITY(),   
            @nErrState = ERROR_STATE();                      
              
        RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;                      
    END CATCH;      
END;
