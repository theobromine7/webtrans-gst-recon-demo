

IF EXISTS (    SELECT 1     FROM sys.objects     WHERE LOWER(name) = 'lgt_sp_postSave_PodForwarding'     AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_postSave_PodForwarding;
END
GO

CREATE PROCEDURE [lgt_sp_postSave_PodForwarding]  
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

    DECLARE @ForwardedStatusElmId INT; 
	
	DECLARE @lForwarded BIT, @sNewPODfwdNo VARCHAR(20) = ''; 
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
@ComponentName = 'PODFWD',
@GeneratedSeriesNumber = @sNewPODfwdNo OUTPUT;

UPDATE TBL_POD_FORWARDED_HEAD
SET podfwd_no = @sNewPODfwdNo WHERE row_id = @nRowId;
END 

print @sNewPODfwdNo
print 'end of no. series generation'

-----------------end num series -------------------

SELECT @lForwarded = TRY_CAST(
    JSON_VALUE(@sJsonEntity, '$.PodForwardedHead.Forwarded')
AS BIT);

    /* 1?? Get FORWARDED status element */
    SELECT @ForwardedStatusElmId = elm.row_id  
    FROM TBL_APP_LIST_ELM elm  
    INNER JOIN TBL_APP_LIST lst  
        ON lst.row_id = elm.list_elm2app_list  
    WHERE lst.list_ref = 'PODFORWARDING'  
      AND elm.name = 'FORWARDED';  

    IF @ForwardedStatusElmId IS NULL  
        RETURN;  

    /* ==========================================================
       2?? RESET DELETED LRs (if explicitly passed)
       ========================================================== */
    IF ISNULL(@sDeletedRowIds, '') <> ''  
    BEGIN  
        UPDATE lr  
        SET lr.pod_fwd_status2app_list_elm = NULL  
        FROM tbl_lr_head lr  
        WHERE lr.row_id IN (  
            SELECT TRY_CAST(value AS INT)  
            FROM STRING_SPLIT(@sDeletedRowIds, ',')  
            WHERE TRY_CAST(value AS INT) IS NOT NULL  
        )  
        AND lr.pod_fwd_status2app_list_elm = @ForwardedStatusElmId;  
    END  

    /* ==========================================================
       3?? MARK ALL LRs IN THIS POD AS FORWARDED
       ========================================================== */
-- Get From Branch
DECLARE @FromBranch INT;
SELECT @FromBranch = pod_frm2branch
FROM TBL_POD_FORWARDED_HEAD
WHERE row_id = @nRowId;

IF ISNULL(@lForwarded, 0) = 1
BEGIN
    UPDATE lr
    SET 
        lr.pod_fwd_status2app_list_elm = @ForwardedStatusElmId,
        lr.pod_current_branch = @FromBranch
    FROM tbl_lr_head lr
    INNER JOIN TBL_POD_FORWARDED_DETAIL det
        ON det.pod2lr_head = lr.row_id
    WHERE det.detailid2pod_forwarded = @nRowId
      AND ISNULL(lr.pod_fwd_status2app_list_elm, 0) <> @ForwardedStatusElmId
	  
	  AND (
    ISNULL(lr.pod_fwd_status2app_list_elm, 0) <> @ForwardedStatusElmId
    OR ISNULL(lr.pod_current_branch, 0) <> @FromBranch);
END


SELECT row_id FROM TBL_POD_FORWARDED_HEAD WHERE row_id = @nRowId;

PRINT @sNewPODfwdNo
PRINT @nRowId 
END;
GO