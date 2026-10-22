IF OBJECT_ID('dbo.lgt_sp_postSave_PodForwarding', 'P') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.lgt_sp_postSave_PodForwarding;
END
GO

CREATE PROCEDURE [dbo].[lgt_sp_postSave_PodForwarding]  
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

    DECLARE 
       -- @ForwardedStatusElmId INT,
        @lForwarded BIT,
        @sNewPODfwdNo VARCHAR(20) = '',
        @DepartmentRowId INT,
        @BranchRowId INT,
        @State INT,
        @TripCategory INT,
        @FromBranch INT,
        @ToBranch INT;

    /* ===============================
       NUMBER SERIES GENERATION
       =============================== */
    SET @DepartmentRowId = NULL;
    SET @BranchRowId = @nLoginBranchRowId;
    SET @State = NULL;
    SET @TripCategory = NULL;

    IF @lIsNewEntry = 1 
    BEGIN 
        EXEC lgt_sp_generate_doc_SeriesNumber 
            @DepartmentRowId = @DepartmentRowId,
            @BranchRowId = @BranchRowId,
            @State = @State,
            @TripCategory = @TripCategory,
            @ComponentName = 'PODFWD',
            @GeneratedSeriesNumber = @sNewPODfwdNo OUTPUT;

        UPDATE TBL_POD_FORWARDED_HEAD
        SET podfwd_no = @sNewPODfwdNo 
        WHERE row_id = @nRowId;
    END 

    /* ===============================
       GET FORWARDED FLAG FROM JSON  --is physically forwarded
       =============================== */
    SELECT @lForwarded = TRY_CAST(
        JSON_VALUE(@sJsonEntity, '$.PodForwardedHead.Forwarded')
    AS BIT);

    
	declare @ForwardedStatusElmId int = dbo.rwf_fn_getAppListElmRowId('PODFORWARDING','FORWARDED');
	print @ForwardedStatusElmId
    /* Optional safety */
    --IF @ForwardedStatusElmId IS NULL
    --BEGIN
    --    RAISERROR('FORWARDED status not found in master.', 16, 1);
    --    RETURN;
    --END

    /* ===============================
       RESET DELETED LRs
       =============================== */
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
      --  AND lr.pod_fwd_status2app_list_elm = @ForwardedStatusElmId;  
    END  

    /* ===============================
       GET FROM & TO BRANCH
       =============================== */
    SELECT 
        @FromBranch = pod_frm2branch,
        @ToBranch   = pod_to2branch
    FROM TBL_POD_FORWARDED_HEAD
    WHERE row_id = @nRowId;

 /* ===============================
   UPDATE LR STATUS (ONLY ACTIVE DETAILS)
   =============================== */

--IF (@lForwarded = 1) -- physically forwarded
BEGIN
    UPDATE lr
    SET 
        lr.pod_fwd_status2app_list_elm = @ForwardedStatusElmId,
        lr.pod_current_branch = @FromBranch
    FROM tbl_lr_head lr
    INNER JOIN TBL_POD_FORWARDED_DETAIL det
        ON det.pod2lr_head = lr.row_id
    WHERE det.detailid2pod_forwarded = @nRowId
      AND lr.row_id NOT IN (
            SELECT TRY_CAST(value AS INT)
            FROM STRING_SPLIT(@sDeletedRowIds, ',')
            WHERE TRY_CAST(value AS INT) IS NOT NULL
      );
END


    /* ===============================
       FINAL OUTPUT
       =============================== */
    SELECT row_id 
    FROM TBL_POD_FORWARDED_HEAD 
    WHERE row_id = @nRowId;

END
GO