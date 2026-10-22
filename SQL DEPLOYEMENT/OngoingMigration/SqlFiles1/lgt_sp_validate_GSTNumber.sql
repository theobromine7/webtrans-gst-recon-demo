

IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_validate_GSTNumber') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_validate_GSTNumber;
END
GO

CREATE PROCEDURE lgt_sp_validate_GSTNumber 
(
    @GSTNumber VARCHAR(50),  
    @RowID INT               
)
AS
BEGIN
    SET NOCOUNT ON;

       IF EXISTS (SELECT 1 FROM tbl_bus_cust WHERE gst_cust_wise = @GSTNumber AND row_id <> @RowID)
    BEGIN
        SELECT 1 AS GSTExists, 'GST Number already exists for another party' AS Message;
    END
    ELSE
    BEGIN
        SELECT 0 AS GSTExists, 'GST Number does not exist' AS Message;
    END
END;
GO

