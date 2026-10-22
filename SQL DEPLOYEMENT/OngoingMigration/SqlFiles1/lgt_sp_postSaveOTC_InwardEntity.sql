if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveOTC_InwardEntity') and type = 'P')
begin
   drop procedure lgt_sp_postSaveOTC_InwardEntity;
end

go
create procedure [dbo].lgt_sp_postSaveOTC_InwardEntity(  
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


/*  VARIABLES FOR NUMBER GENERATION */
   DECLARE 
    @DepartmentRowId INT,
    @BranchRowId INT,
    @State INT,
    @TripCategory INT,
    @sNewTransferNo VARCHAR(20);
/* GET VALUES FROM JSON  */
SELECT
    @DepartmentRowId = JSON_VALUE(@sJsonEntity, '$.DepartmentRowId'),
    @BranchRowId     = JSON_VALUE(@sJsonEntity, '$.BranchRowId'),
    @State           = JSON_VALUE(@sJsonEntity, '$.State'),
    @TripCategory    = JSON_VALUE(@sJsonEntity, '$.TripCategory');

/* NUMBER GENERATION START */
IF @lIsNewEntry = 1
BEGIN
    EXEC lgt_sp_generate_doc_SeriesNumber
        @DepartmentRowId       = @DepartmentRowId,
        @BranchRowId           = @nLoginBranchRowId,
        @State                 = @State,
        @TripCategory          = @TripCategory,
        @ComponentName         = 'OTCINWARD',
        @GeneratedSeriesNumber = @sNewTransferNo OUTPUT;

    UPDATE OTC_Inward_head
    SET inward_id = @sNewTransferNo
    WHERE row_id = @nRowId;
END
/*  NUMBER GENERATION END */
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';  
   declare @sNewLhsNo varchar(20) = '';  
  
   goto Normal_Exit;  
  
Custom_Error_Exit:  
   throw 50001, @sCustomErrMsg, 0;  
  
Normal_Exit:  
  
end;  
  