IF EXISTS (
    SELECT 1 
    FROM sys.all_objects 
    WHERE LOWER(name) = LOWER('lgt_sp_SelectPartyForUser') 
    AND type = 'P'
)
DROP PROCEDURE lgt_sp_SelectPartyForUser;
GO


CREATE PROCEDURE lgt_sp_SelectPartyForUser      
 @nTopRows INT,                
 @sUserSearchText VARCHAR(30),                
 @sUmbrellaSearchText VARCHAR(30),                
 @sExcludeRowIds VARCHAR(2000),            
 @sLoginBranchRowId INT = 0
AS      
BEGIN TRY                    

DECLARE 
    @sErrMsg NVARCHAR(1000), 
    @nErrServ SMALLINT, 
    @nErrState SMALLINT, 
    @sCustomErrMsg VARCHAR(255) = '';

SELECT TOP (@nTopRows)

       bc.row_id AS Code , bc.bc_type2app_elm, bc.cust_name AS Text FROM TBL_BUS_CUST bc

INNER JOIN TBL_APP_LIST_ELM ale
       ON ale.row_id = bc.bc_type2app_elm 

WHERE 
      bc.cust_name LIKE @sUserSearchText
  AND ale.elm_ref <> 'WALK-IN_ENQ.'

ORDER BY bc.cust_name;


GOTO Normal_Exit;


Custom_Error_Exit:
RAISERROR (@sCustomErrMsg, 0, 0) WITH NOWAIT;


Normal_Exit:

END TRY                    

BEGIN CATCH                     
    SELECT 
        @sErrMsg = ERROR_MESSAGE(), 
        @nErrServ = ERROR_SEVERITY(), 
        @nErrState = ERROR_STATE();

    RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;
END CATCH;