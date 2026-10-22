

IF OBJECT_ID('dbo.Split_01', 'TF') IS NOT NULL
BEGIN
    DROP FUNCTION dbo.Split_01;
END
GO

CREATE FUNCTION [dbo].[Split_01](@String nvarchar(max), @Delimiter char(1))    
RETURNS @Results TABLE (Items nvarchar(300))    
AS    
BEGIN    
    DECLARE @INDEX INT    
    DECLARE @SLICE nvarchar(4000)    

    SELECT @INDEX = 1    

    WHILE @INDEX != 0    
    BEGIN    
        SELECT @INDEX = CHARINDEX(@Delimiter, @STRING)    

        IF @INDEX != 0    
            SELECT @SLICE = LEFT(@STRING, @INDEX - 1)    
        ELSE    
            SELECT @SLICE = @STRING    

        INSERT INTO @Results(Items) VALUES(@SLICE)    

        SELECT @STRING = RIGHT(@STRING, LEN(@STRING) - @INDEX)    

        IF LEN(@STRING) = 0 BREAK    
    END    

    RETURN    
END
GO
