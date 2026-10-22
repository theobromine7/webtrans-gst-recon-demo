

CREATE OR ALTER PROCEDURE [dbo].[lgt_sp_getServiceSubJobEntityGraph]
    @nEntityRowId INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- ======================================
        -- 1. Validate Input
        -- ======================================
        IF @nEntityRowId IS NULL OR @nEntityRowId <= 0
        BEGIN
            RAISERROR('Invalid SERVICE SUBJOB RowId provided.', 16, 1);
            RETURN;
        END

        -- ======================================
        -- 2. Main Job Sub Type Entity
        -- ======================================
        SELECT 
            JST.row_id,
            JST.job_type as JobType_Code,
            JST.subjob_name,
            JT.name as JobType_Text,
            JST.is_active,
            JST.created_date
        FROM 
            TBL_SERVICE_SUBJOB JST
        INNER JOIN 
            TBL_APP_LIST_ELM JT ON JST.job_type = JT.row_id
        WHERE 
            JST.row_id = @nEntityRowId;

    

    END TRY
    BEGIN CATCH
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT = ERROR_SEVERITY();
        RAISERROR(@ErrMsg, @ErrSeverity, 1);
    END CATCH
END
GO
