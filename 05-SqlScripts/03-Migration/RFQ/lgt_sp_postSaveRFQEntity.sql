


IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_postSaveRFQEntity') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_postSaveRFQEntity;
END
GO

--CREATE procedure [dbo].[lgt_sp_postSaveRFQEntity]
--(    
--   @nRowId int,    
--   @lIsNewEntry bit,       
--   @nLoginBranchRowId int,      
--   @sFinancialYear varchar(4),    
--   @sJsonEntity varchar(max)    
    
--)       
--as    
--begin     
--   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';         
    
--     declare @nBusDept int 
--   select @nBusDept = row_id2bus_dept from TBL_RFQ_HEAD where row_id=@nRowId; 
-- -- select doc_id from tbl_head where row_id =   @nRowId
  
--  if(@lIsNewEntry=1)
--  begin
-- DECLARE @LatestRFQNumber VARCHAR(20), @NextRFQNumber VARCHAR(20), @SerialNumber INT;
---- Get the most recent RFQ for the current month
--SELECT TOP 1 @LatestRFQNumber = rfq_id  FROM tbl_RFQ_HEAD  WHERE Format(rfq_date,'yyMM') =Format(getDate(),'yyMM') ORDER BY rfq_id DESC;
---- Extract the serial number part from the last RFQ number
----IF @LatestRFQNumber IS NOT NULL 
----BEGIN 
----    SET @SerialNumber = CAST(SUBSTRING(@LatestRFQNumber, 8,5) AS INT) + 1; -- Extract last 4 digits and increment
----END
----ELSE
----BEGIN
----    SET @SerialNumber = 1; -- If no RFQ exists, start with 0001
----END

---- Generate the next RFQ number

----update TBL_RFQ_HEAD Set rfq_id= CONCAT('RFQ',Format(getDate(),'yyMM'), RIGHT('00000' + CAST(@SerialNumber AS VARCHAR(5)), 5)) Where row_id=@nRowId
--End

--   if @lIsNewEntry = 1  
--   begin  
--   declare @rfqdate datetime = getdate()  ,  @sNewRfqNo NVARCHAR(50) = ''; 
      
--       --exec [dbo].[lgt_sp_GetNewDocNo]    
--       --     @DocType = 'RFQ',     
--       --     @DocTypeId = 268435644,  
--       --     @SrcTblId = 0,  
--       --     @IsAutoNum_FinYearwise = 0,  
--       --     @DocDate = @rfqdate,  
--       --     @nBusDept = null,  
--       --     @DOCNO = @sNewRfqNo output;  
--    declare @GeneratedSeriesNumber VARCHAR(30)
-- exec lgt_sp_getSeriesNumber @nBusDept, 'RFQ', @GeneratedSeriesNumber out
--       -- Update the new LHS number in the table  
--       update TBL_RFQ_HEAD   
--       set rfq_id = @GeneratedSeriesNumber ,row_id2bus_acc =268435457
--       where row_id = @nRowId;  
--   end 

       
--   goto Normal_Exit;    
    
--Custom_Error_Exit:    
--   throw 50001, @sCustomErrMsg, 0;    
    
--Normal_Exit:    
    
--end;    

create proc [dbo].[lgt_sp_postSaveRFQEntity]
(
    @nRowId INT,    
    @lIsNewEntry BIT,    
    @nLoginBranchRowId INT,    
    @sFinancialYear VARCHAR(4),    
   -- @sAddedRowIds VARCHAR(3000),    
    --@sDeletedRowIds VARCHAR(3000),    
    @sJsonEntity VARCHAR(MAX) 
)
AS    
BEGIN    
    DECLARE @sCustomErrMsg VARCHAR(500) = '', @sGrnSaveFailedMsg VARCHAR(500) = '';    
    DECLARE @sNewGrnNo VARCHAR(20) = '';   

select row_id from TBL_RFQ_HEAD where row_id = @nRowId;

GOTO Normal_Exit;

Normal_Exit:
    RETURN;
END