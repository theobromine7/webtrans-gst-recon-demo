if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveBatteryEntity') and type = 'P') 
begin 
drop procedure lgt_sp_postSaveBatteryEntity;
end
go 
create procedure [dbo].lgt_sp_postSaveBatteryEntity
(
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

   DECLARE @IsFinal BIT;

SELECT @IsFinal = ISNULL(IsFinal, 0)
FROM TBL_Battery_Head
WHERE row_id = @nRowId;
IF (@IsFinal = 1)
BEGIN
  exec LGT_SP_BATTERY_POSTING_AUTHORISED @nRowId;
  
  end

DECLARE
@sCustomErrMsg VARCHAR(500) = '',
@sNewBatteryNo VARCHAR(20) = ''; 


DECLARE
@DepartmentRowId INT, 
@BranchRowId INT, 
@State INT, 
@TripCategory INT; 

SELECT 
@DepartmentRowId = JSON_VALUE(@sJsonEntity,'$.DepartmentRowId'), 
@BranchRowId = JSON_VALUE(@sJsonEntity, '$.BranchRowId'), 
@State = JSON_VALUE(@sJsonEntity, '$.State'), 
@TripCategory = JSON_VALUE(@sJsonEntity, '$.TripCategory'); 
--@sLhsSaveFailedMsg varchar(500) = ''; --declare @sNewLhsNo varchar(20) = '';

IF @lIsNewEntry = 1 
BEGIN 
EXEC lgt_sp_generate_doc_SeriesNumber 
@DepartmentRowId = @DepartmentRowId,
@BranchRowId = @nLoginBranchRowId,
@State = @State,
@TripCategory = @TripCategory,
@ComponentName = 'BATTERY',
@GeneratedSeriesNumber = @sNewBatteryNo OUTPUT;

UPDATE TBL_Battery_Head
SET battery_id = @sNewBatteryNo WHERE row_id = @nRowId;
END 


--select row_id from TBL_Battery_Head where row_id = @nRowId; 
SELECT row_id FROM TBL_Battery_Head WHERE row_id = @nRowId;

PRINT @sNewBatteryNo
PRINT @nRowId 
goto Normal_Exit; 
Custom_Error_Exit:
throw 50001, @sCustomErrMsg, 0; 
Normal_Exit: 

end;