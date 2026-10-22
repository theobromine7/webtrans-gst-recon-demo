
GO

/****** Object:  UserDefinedFunction [dbo].[fn_Two_Date_Diff_In_DD_HH_MM]    Script Date: 11/28/2025 5:28:20 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

 
-- =============================================
-- Author:		Mahesh Bankar
-- Create date: 2020-01-24
-- Description:	<Description,,>
-- =============================================
-- select [dbo].[fn_Two_Date_Diff_In_DD_HH_MM] ('2023-01-03 08:25' , '2023-01-03 10:25')
CREATE FUNCTION [dbo].[fn_Two_Date_Diff_In_DD_HH_MM]
(
	-- Add the parameters for the function here
	 @MinDate Datetime,   
     @MaxDate Datetime
)
RETURNS  VARCHAR(100)--@DateDiffer
AS
BEGIN
 if (@MinDate is null or @MaxDate is null) return 0
 if (@MinDate ='01/01/1900 00:00:00' or @MaxDate ='01/01/1900 00:00:00') return 0
	-- Declare the return variable here
	DECLARE @DateDiffer as VARCHAR(100);

	 select @DateDiffer=cast(cast(DATEDIFF(MINUTE,MIN(@MinDate),@MaxDate) /  1440 as int) as varchar(4)) + 
	 Right(CONVERT(CHAR(8),DATEADD(SECOND,DATEDIFF(MINUTE,MIN(@MinDate),@MaxDate) % 1440 ,0),108) ,6)
	RETURN @DateDiffer;

END
GO


