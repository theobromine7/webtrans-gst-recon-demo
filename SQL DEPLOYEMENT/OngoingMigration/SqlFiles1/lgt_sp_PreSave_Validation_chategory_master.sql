if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_PreSave_Validation_chategory_master' and type = 'P')
begin
   drop procedure lgt_sp_PreSave_Validation_chategory_master;
end

go
create PROCEDURE lgt_sp_PreSave_Validation_chategory_master
(
    @JsonData NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @RowId        NVARCHAR(50),
        @Title        NVARCHAR(200),
    
        @DbTitle      NVARCHAR(200)
    
  

    SELECT
        @RowId      = JSON_VALUE(@JsonData, '$.categoryMaster.RowId'),
        @Title      = JSON_VALUE(@JsonData, '$.categoryMaster.category_name')
    
		

    IF (@RowId IS NULL OR @RowId = '' OR @RowId = '-1')
        SET @RowId = NULL;


     --     EDIT MODE VALIDATION
    
	

    IF @RowId IS NOT NULL
       AND EXISTS (SELECT 1 FROM TBL_CATEGORY_MASTER  WHERE row_id = @RowId)
    BEGIN
        -- Get existing values
        SELECT
            @DbTitle   = category_name
         
        FROM TBL_CATEGORY_MASTER
        WHERE row_id = @RowId;

        -- If nothing changed → allow save
        IF (@DbTitle = @Title)
        BEGIN
            SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
            RETURN;
        END

        -- Duplicate TITLE check (excluding self)
        IF EXISTS ( SELECT 1 FROM TBL_CATEGORY_MASTER WHERE category_name = @Title AND row_id <> @RowId )
        BEGIN
            SELECT 0 AS IsValid, 'Category already exists.' AS [Message];
            RETURN;
        END

        -- Duplicate CHARGE CODE check (excluding self)
    
        
    END
    ELSE
    BEGIN
   
        --    NEW MODE VALIDATION
        

        IF EXISTS ( SELECT 1 FROM TBL_CATEGORY_MASTER WHERE category_name = @Title )
        BEGIN
            SELECT 0 AS IsValid, 'Category already exists.' AS [Message];
            RETURN;
        END

    END



    SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
END
