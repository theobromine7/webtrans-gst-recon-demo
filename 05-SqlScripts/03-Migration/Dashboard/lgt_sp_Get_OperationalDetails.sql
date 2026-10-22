IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE name = 'lgt_sp_Get_OperationalDetails' 
    AND type = 'P'
)
DROP PROCEDURE lgt_sp_Get_OperationalDetails
GO

CREATE PROCEDURE lgt_sp_Get_OperationalDetails  --lgt_sp_Get_OperationalDetails 'Pending Connected To Hub'
(
    @Description VARCHAR(200)
)
AS
BEGIN

    DECLARE @Count INT

    SELECT @Count = Count
    FROM Tbl_Static_OperationalCount
    WHERE Description = @Description


    SELECT TOP (@Count)
        ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) AS Id,
        'Customer ' + CAST(ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) AS VARCHAR) AS Customer,
        @Description AS Status,
        DATEADD(DAY, -ROW_NUMBER() OVER(ORDER BY (SELECT NULL)), GETDATE()) AS Date
    FROM sys.objects

END
GO