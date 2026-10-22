IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectPartyForReport') AND type = 'P')
BEGIN
   DROP PROCEDURE lgt_sp_SelectPartyForReport;
END
GO  
--select * from tbl_bus_cust where row_id = 268491642
 -- lgt_sp_SelectPartyForReport 1500,'%','%%','','',268436333,268435457
CREATE PROCEDURE lgt_sp_SelectPartyForReport            
(          
    @nTopRows INT,                         
    @sUserSearchText VARCHAR(30),     
    @sUmbrellaSearchText VARCHAR(30),                        
    @sExcludeRowIds VARCHAR(2000),  
    @nCustomer INT = 0,
    @sLoginBranchRowId INT = 0,  
    @nLoggedInBusAccRowId INT = 268435457       
)               
AS            
BEGIN TRY          
      
    DECLARE @sErrMsg NVARCHAR(1000), @nErrServ SMALLINT, @nErrState SMALLINT, @sCustomErrMsg VARCHAR(255) = '';                                  
    DECLARE @nRowCount INT = 0, @nStartRow INT = 0, @nEndRow INT = 0, @nNoOfPages INT = 0, @nEffectivePageNo INT = 0;             
    DECLARE @nAreaRowId INT = 0, @nDistrictRowId INT = 0;            

    DECLARE @nActiveRowId INT = ( 
        SELECT top 1 b.row_id   
        FROM tbl_app_list_elm b
        JOIN tbl_app_list a ON b.list_elm2app_list = a.row_id  
        WHERE b.elm_ref = 'ACTIVE'
		AND a.name = 'Object Status'
    );             

    DECLARE @aCustTypes TABLE (RowId INT, CustType VARCHAR(1));               
      
    INSERT INTO @aCustTypes  
    SELECT top 1 b.row_id, LEFT(b.elm_ref, 1)  
    FROM tbl_app_list a
    JOIN tbl_app_list_elm b ON b.list_elm2app_list = a.row_id            
    WHERE a.name = 'Account Types'          
      AND b.elm_ref IN ('CORPORATE_CUSTOMER');                

    SELECT TOP (@nTopRows)   
        a.row_id AS Code, 
        a.cust_name AS Text,   
          
        CASE             
            WHEN (a.bc_type2app_elm In (SELECT top 1 RowId FROM @aCustTypes WHERE CustType = 'C')) THEN 'Corporate'            
        END AS CustType                    
        
    FROM tbl_bus_cust a
    LEFT JOIN TBL_ADDRESS b ON b.row_id = a.bc2primary_addr  
    LEFT JOIN TBL_AREA area ON area.row_id = b.address2area
    LEFT JOIN TBL_CITY city ON city.row_id = area.area_belongs2city
    LEFT JOIN TBL_BRANCH branch ON branch.row_id = a.bus_cust_belongs2branch
    JOIN tbl_app_list_elm c ON a.bc_status2app_elm = c.row_id              
    WHERE ISNULL(a.is_sbp, 0) < 1            
        AND c.row_id = @nActiveRowId  
      --AND (a.party_belongsto_customer = @nCustomer OR @nCustomer = 0)  
      --AND a.cust_belongs2bus_ac = @nLoggedInBusAccRowId  
      AND a.bc_type2app_elm IN (SELECT RowId FROM @aCustTypes WHERE CustType = 'C')
	  And a.bc_type2app_elm is Not Null
      AND a.cust_name LIKE @sUserSearchText;          
    GOTO Normal_Exit;                                  

Custom_Error_Exit:                  
    ;RAISERROR (@sCustomErrMsg, 0, 0) WITH NOWAIT;                    

Normal_Exit:                          
END TRY       
BEGIN CATCH         
    SELECT @sErrMsg = ERROR_MESSAGE(), @nErrServ = ERROR_SEVERITY(), @nErrState = ERROR_STATE();       
    ;RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;        
END CATCH;
GO
