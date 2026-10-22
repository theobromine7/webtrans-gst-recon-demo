if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectCustomerLocation') and type = 'P')
begin
   drop procedure lgt_sp_SelectCustomerLocation;
end

go
CREATE PROCEDURE [dbo].[lgt_sp_SelectCustomerLocation]         
(        
    @nTopRows INT,        
    @sUserSearchText VARCHAR(30),        
    @sUmbrellaSearchText VARCHAR(30),        
    @sExcludeRowIds VARCHAR(2000),        
    @sLoginBranchRowId INT = 0 ,    
    @nCustomer int = 0    
)        
-- lgt_sp_SelectCustomerLocation 200,'','%','',0,268542022
AS        
BEGIN        
    -- Declare all variables at the start        
    DECLARE @sErrMsg NVARCHAR(1000);        
    DECLARE @nErrServ SMALLINT;        
    DECLARE @nErrState SMALLINT;        
    DECLARE @sCustomErrMsg NVARCHAR(255) = N'';        
        
    BEGIN TRY        
        -- Select query with joins        
        SELECT TOP (@nTopRows)         
            a.row_id AS Code,        
            a.[location] AS Text,        
            a.billing_party AS BillingParty_Code,        
            b.cust_name AS BillingParty_Text,        
            --b.bc2primary_addr AS BillingParty_Address,   
   adress.row_id AS BillingPartyAddress_Code,   
      (adress.line1 +' '+ adress.line2) AS BillingPartyAddress_Text,     
            a.branch_id2branch AS Branch_Code,  
			br.branch_name as Branch_Text,
            a.dept2bus_dept AS Dept_Code,        
           -- bd.name AS Dept_Text        
            '' AS Dept_Text        
        FROM         
            tbl_location a        
        LEFT JOIN         
            tbl_bus_cust b ON a.billing_party = b.row_id 
			left join TBL_BRANCH br on a.branch_id2branch = br.row_id
        --JOIN         
        --    TBL_BUS_DEPT bd ON a.dept2bus_dept = bd.row_id    
     --LEFT JOIN   
 -- TBL_ADDRESS ad on b.bc2primary_addr = ad.row_id  

  --
   LEFT JOIN TBL_ADDRESS adress ON adress.party2bus_cust = b.row_id  -- Join with address based on party2bus_cust
    LEFT JOIN TBL_AREA area ON area.row_id =adress.address2area -- Join to fetch Area Address
	--
        WHERE   a.party = @nCustomer    
  and a.location LIKE '%' + @sUserSearchText + '%'        
        ORDER BY         
            a.location;        
        
        -- Exit point        
        GOTO Normal_Exit;        
        
        -- Custom error exit        
        Custom_Error_Exit:        
            RAISERROR (@sCustomErrMsg, 16, 1) WITH NOWAIT;        
        
        -- Normal exit        
        Normal_Exit:        
            RETURN;        
    END TRY        
    BEGIN CATCH        
        -- Capture and raise the error        
        SET @sErrMsg = ERROR_MESSAGE();        
        SET @nErrServ = ERROR_SEVERITY();        
        SET @nErrState = ERROR_STATE();        
        RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;        
    END CATCH;        
END; 