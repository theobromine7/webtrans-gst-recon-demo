

IF EXISTS ( SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_postSave_PodSubmission'  AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_postSave_PodSubmission;
END
GO
CREATE    PROCEDURE [dbo].[lgt_sp_postSave_PodSubmission]   
(    
     @nRowId INT,
    @lIsNewEntry BIT,
    @nLoginBranchRowId INT,
    @sFinancialYear VARCHAR(20),
    @sAddedRowIds VARCHAR(3000),
    @sDeletedRowIds VARCHAR(3000),
    @sJsonEntity VARCHAR(MAX)  
)    
AS    
  
   
BEGIN    
    SET NOCOUNT ON;    
    
    DECLARE @ForwardedStatusElmId INT,    @sNewPODSUBNo VARCHAR(20) = ''; 
----------num scheme-------------	
	DECLARE
@DepartmentRowId INT, 
@BranchRowId INT, 
@State INT, 
@TripCategory INT; 

SELECT 
--@DepartmentRowId = JSON_VALUE(@sJsonEntity,'$.DepartmentRowId'), 
--@BranchRowId = JSON_VALUE(@sJsonEntity, '$.BranchRowId'), 
--@State = JSON_VALUE(@sJsonEntity, '$.State'), 
--@TripCategory = JSON_VALUE(@sJsonEntity, '$.TripCategory'); 


    @DepartmentRowId = NULL,  -- or correct dept if applicable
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
@ComponentName = 'PODSUB',
@GeneratedSeriesNumber = @sNewPODSUBNo OUTPUT;

UPDATE TBL_POD_SUBMISSION_HEAD
SET pod_submission_no = @sNewPODSUBNo WHERE row_id = @nRowId;
END 

print @sNewPODSUBNo
print 'end of no. series generation'

-----------------end num series -------------------
    
    
    /* Get FORWARDED status element */    
    SELECT @ForwardedStatusElmId = elm.row_id    
    FROM TBL_APP_LIST_ELM elm    
    INNER JOIN TBL_APP_LIST lst    
        ON lst.row_id = elm.list_elm2app_list    
    WHERE lst.list_ref = 'PODSUBMISSION'    
      AND elm.name = 'SUBMITTED';    

	  print @ForwardedStatusElmId
    
    /* Safety */    
    IF @ForwardedStatusElmId IS NULL    
        RETURN;    
    
    /*RESET previously forwarded LRs NOT present anymore */    
    UPDATE lr    
    SET lr.pod_sub_status2app_list_elm = NULL    
    FROM tbl_lr_head lr    
    WHERE lr.pod_sub_status2app_list_elm = @ForwardedStatusElmId    
      AND lr.row_id NOT IN (    
            SELECT d.pod2lr_head    
            FROM tbl_pod_submission_detail d    
            WHERE d.submissiondet2_submissionhd = @nRowId    
      );    
    
    /* MARK currently linked LRs as FORWARDED */    
    UPDATE lr    
    SET lr.pod_sub_status2app_list_elm = @ForwardedStatusElmId    
    FROM tbl_lr_head lr    
    INNER JOIN tbl_pod_submission_detail d    
        ON d.pod2lr_head = lr.row_id    
    WHERE d.submissiondet2_submissionhd = @nRowId;    

	----------------------------------------------------------------------------
	SELECT row_id FROM TBL_POD_SUBMISSION_HEAD WHERE row_id = @nRowId;
    
END 