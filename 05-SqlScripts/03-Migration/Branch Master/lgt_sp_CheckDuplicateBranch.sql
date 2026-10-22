if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_CheckDuplicateBranch') and type = 'P')
begin
 drop procedure lgt_sp_CheckDuplicateBranch;
end
go

-- EXEC lgt_sp_CheckDuplicateBranch '1000','hadapsar', 0;
Create PROCEDURE lgt_sp_CheckDuplicateBranch  
(  
    @branch_id   NVARCHAR(100),  
    @branch_name NVARCHAR(200),
    @row_id      BIGINT  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    IF EXISTS (  
        SELECT 1  
        FROM tbl_branch WITH (NOLOCK)  
        WHERE 
        (
            LTRIM(RTRIM(branch_id)) = LTRIM(RTRIM(@branch_id))  
            OR LTRIM(RTRIM(branch_name)) = LTRIM(RTRIM(@branch_name))  
        )
        AND row_id <> @row_id  
    )  
    BEGIN  
        SELECT  
            branch_id   AS DuplicateBranchId,
            branch_name AS DuplicateBranchName,
            CASE 
                WHEN LTRIM(RTRIM(branch_id)) = LTRIM(RTRIM(@branch_id)) 
                 AND LTRIM(RTRIM(branch_name)) = LTRIM(RTRIM(@branch_name))
                    THEN 'BOTH'
                WHEN LTRIM(RTRIM(branch_id)) = LTRIM(RTRIM(@branch_id)) 
                    THEN 'BRANCH_ID'
                WHEN LTRIM(RTRIM(branch_name)) = LTRIM(RTRIM(@branch_name)) 
                    THEN 'BRANCH_NAME'
            END AS DuplicateType
        FROM tbl_branch WITH (NOLOCK)  
        WHERE 
        (
            LTRIM(RTRIM(branch_id)) = LTRIM(RTRIM(@branch_id))  
            OR LTRIM(RTRIM(branch_name)) = LTRIM(RTRIM(@branch_name))  
        )
        AND row_id <> @row_id;  
    END  
    ELSE  
    BEGIN  
        SELECT 
            NULL AS DuplicateBranchId,
            NULL AS DuplicateBranchName,
            NULL AS DuplicateType;
    END  
END;  
