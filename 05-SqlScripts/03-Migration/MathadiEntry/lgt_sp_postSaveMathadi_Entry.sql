
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveMathadi_Entry') and type = 'P')
begin
	 drop procedure lgt_sp_postSaveMathadi_Entry;
end
go

create proc lgt_sp_postSaveMathadi_Entry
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
    DECLARE @sCustomErrMsg VARCHAR(500) = '', @sLhsSaveFailedMsg VARCHAR(500) = '';    
    DECLARE @sNewLhsNo VARCHAR(20) = '';   

    DECLARE  @sNewMathadiId VARCHAR(20) = '';  

	-------------------------num generation-----------------  
 DECLARE  
@DepartmentRowId INT,   
@BranchRowId INT,   
@State INT,   
@TripCategory INT;   
  
SELECT   

    @DepartmentRowId = NULL, 
    @BranchRowId = @nLoginBranchRowId,  
    @State = NULL,  
    @TripCategory = NULL;  
  
  
IF @lIsNewEntry = 1   
BEGIN   
EXEC lgt_sp_generate_doc_SeriesNumber   
@DepartmentRowId = @DepartmentRowId,  
@BranchRowId = @nLoginBranchRowId,  
@State = @State,  
@TripCategory = @TripCategory,  
@ComponentName = 'MATHADI',  
@GeneratedSeriesNumber = @sNewMathadiId OUTPUT;  
  
UPDATE TBL_MATHADIHEAD  
SET mathadi_id = @sNewMathadiId WHERE row_id = @nRowId;  
END   
  
print @sNewMathadiId  
print 'end of no. series generation'  


-----------------end num series -------------------  


select row_id from TBL_MATHADIHEAD where row_id = @nRowId;

GOTO Normal_Exit;    
    
Custom_Error_Exit:    
    THROW 50001, @sCustomErrMsg, 0; 
Normal_Exit:    
    RETURN;    
END; 





