  
  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveCustomerTicket') and type = 'P')
  begin
   drop procedure lgt_sp_postSaveCustomerTicket;
  end
  go

   create proc lgt_sp_postSaveCustomerTicket
	 (     
	 @nRowId INT,        
	 @lIsNewEntry BIT,         
	 @nLoginBranchRowId INT,      
	 @sFinancialYear VARCHAR(4),     
	 @sAddedRowIds VARCHAR(3000),     
	 @sDeletedRowIds VARCHAR(3000),           
     @sJsonEntity VARCHAR(MAX)  
	 ) 

	 AS     
	 BEGIN        
	 DECLARE @sCustomErrMsg VARCHAR(500) = ''; 
	 
  DECLARE @sNewTicketId VARCHAR(20) = '';     
 -------------------------num generation-----------------    
 DECLARE    
@DepartmentRowId INT,     
@BranchRowId INT,     
@State INT,     
@TripCategory INT; 

SELECT   



	  
    @DepartmentRowId = NULL,  -- or correct dept if applicable    
    @BranchRowId = @nLoginBranchRowId,    
    @State = NULL,    
    @TripCategory = NULL;  
	IF @lIsNewEntry = 1     
BEGIN     
	 EXEC lgt_sp_generate_doc_SeriesNumber     
     @DepartmentRowId = @DepartmentRowId,    
     @BranchRowId = @BranchRowId,    
     @State = @State,    
     @TripCategory = @TripCategory,    
     @ComponentName = 'CUSTOMERTICKET',    
     @GeneratedSeriesNumber = @sNewTicketId OUTPUT;    
    
UPDATE tbl_customer_ticket    
SET ticket_id = @sNewTicketId WHERE row_id = @nRowId;    
END     
    
print @sNewTicketId    
print 'end of no. series generation'    
    
-----------------end num series -------------------   
	 
	 select row_id from tbl_customer_ticket where row_id = @nRowId;    
	 GOTO Normal_Exit;           
	 Custom_Error_Exit:       

	 THROW 50001, @sCustomErrMsg, 0;    Normal_Exit:     
	 RETURN;     
	 END;