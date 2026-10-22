
      --               exec lgt_sp_postSaveForLedgersEntity 
      --                  @nRowId = 805309136,
      --                  @lIsNewEntry = 1,
      --                  @nLoginBranchRowId = 268436333,
      --                  @sFinancialYear = '2025-2026',
      --                  @sAddedRowIds = '',
      --                  @sDeletedRowIds = '',
      --                  @sJsonEntity = '{"ledgersDataModel":{"RowId":805309136,"Ledger":"adeeb","OpenBalance":546.0,
					 --"BillwiseBalance":true,"Ledgers2Maingroup":{"Code":"268435485","Text":"Secured Loans"},
					 --"Groupname":null,"Status":{"Code":"268435547","Text":null},"Ledger2BusAcc":{"Code":"-1","Text":null},
					 --"CostCenterApplicable":true,"LedgersObjType2AppElm":{"Code":"999539057","Text":null},
					 --"EffectiveDate":"2025-12-05T18:03:00","CreateDate":"2025-12-05T12:33:54.9173716Z","ModifyDate":null,
					 --"CreateUser":{"Code":"268435552","Text":null},"ModifyUser":{"Code":"-1","Text":null},
					 --"CreatedIP":null,"UpdatedIP":null,"CreatedByBranch":{"Code":"268436333","Text":null},
					 --"UpdatedByBranch":{"Code":"-1","Text":null},"DataState":{"DBAction":0,"Valid":false,"Filtered":false}},
					 --"ledgers2CostCategory":[{"ParentRowId":-1,"CostCategory":{"Code":"268435461","Text":"Fleet"},"DataState":{"DBAction":0,"Valid":false,"Filtered":false}}],
					 --"ledgersDepartment":[{"RowId":2000,"ParentRowId":-1,"Department":{"Code":"268435502","Text":"Sales"},"DataState":{"DBAction":0,"Valid":false,"Filtered":false}}]}'
	        
    if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveForLedgersEntity') and type = 'P')
begin
   drop procedure lgt_sp_postSaveForLedgersEntity;
end

go
create procedure [dbo].lgt_sp_postSaveForLedgersEntity(  
   @nRowId int,  
   @lIsNewEntry bit,     
   @nLoginBranchRowId int,    
   @sFinancialYear varchar(4),     
   @sAddedRowIds varchar(3000),    
   @sDeletedRowIds varchar(3000),  
   @sJsonEntity varchar(max)  
)     
as  
begin   
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';  
   declare @sNewLhsNo varchar(20) = '';  declare @CostCategoryCode INT; 
  
  ----------------------------------------------
-- Save CostCategory mapping
----------------------------------------------

SET @CostCategoryCode = TRY_CAST(
    JSON_VALUE(@sJsonEntity, '$.ledgers2CostCategory.CostCategory.Code')
AS INT);
delete from TBL_M2M_M2M_LEDGERS2COST_CATEGORY where row_id_137 = @nRowId;

INSERT INTO TBL_M2M_M2M_LEDGERS2COST_CATEGORY
    (
        row_id_137,
        row_id_179
    )
    VALUES
    (
        @nRowId,
        @CostCategoryCode
    );
  
  select row_id from TBL_LEDGERS where row_id = @nRowId;
     
   goto Normal_Exit;  
  
Custom_Error_Exit:  
   throw 50001, @sCustomErrMsg, 0;  
  
Normal_Exit:  
  
end;  
  