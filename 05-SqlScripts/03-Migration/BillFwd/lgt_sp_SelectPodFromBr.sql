IF EXISTS (    SELECT 1     FROM sys.objects     WHERE LOWER(name) = 'lgt_sp_SelectPodFromBr'     AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_SelectPodFromBr;
END
GO
-- lgt_sp_SelectPodFromBr 200,'%%','%%','',268435584
create PROCEDURE [dbo].[lgt_sp_SelectPodFromBr]
(  
    @nTopRows INT = 200,  
    @sUserSearchText VARCHAR(50) = '%',  
    @sUmbrellaSearchText VARCHAR(50) = NULL,  
    @sExcludeRowIds VARCHAR(2000) = NULL,
    @LoginUserRowId BIGINT
)  
AS  
BEGIN TRY  

    DECLARE @ContactId BIGINT;

    -- Step 1: Get Contact from User
    SELECT TOP 1 @ContactId = row_id
    FROM TBL_CONTACT
    WHERE contact_user2user = @LoginUserRowId;

    -- Step 2: Get ONLY mapped branches
    SELECT TOP(@nTopRows)  
        B.row_id AS Code,  
        B.branch_name AS Text  
    FROM TBL_CNTCT_WRKNG_BRNCH W
    INNER JOIN TBL_BRANCH B 
        ON B.row_id = W.wrk_branch2branch
    INNER JOIN TBL_APP_LIST_ELM A 
        ON B.branch_status2app_elm = A.row_id
    WHERE 
        W.wrkng_cntact2contact = @ContactId
        AND ISNULL(W.work_as_perm,0) = 1
        AND A.elm_ref = 'ACTIVE'
        
    
        AND (
            @sUserSearchText = '%' 
            OR B.branch_name LIKE @sUserSearchText + '%'
        )

   
        AND (
            @sExcludeRowIds IS NULL 
            OR B.row_id NOT IN (
                SELECT TRY_CAST(value AS INT) 
                FROM STRING_SPLIT(@sExcludeRowIds, ',')
            )
        )

    ORDER BY B.branch_name;  

END TRY  
BEGIN CATCH  
    DECLARE @ErrMsg NVARCHAR(1000), @ErrSeverity SMALLINT, @ErrState SMALLINT;  
    SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY(), @ErrState = ERROR_STATE();  
    RAISERROR (@ErrMsg, @ErrSeverity, @ErrState) WITH NOWAIT;  
END CATCH
GO

--insert into TBL_CNTCT_WRKNG_BRNCH(row_id,work_as_perm,from_dt,to_dt,wrk_branch2branch,wrkng_cntact2contact)
--values (268451191,1,SYSDATETIME(),SYSDATETIME(),268436206,268436179)


