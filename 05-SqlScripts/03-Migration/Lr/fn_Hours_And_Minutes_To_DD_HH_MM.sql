
GO

/****** Object:  UserDefinedFunction [dbo].[fn_Hours_And_Minutes_To_DD_HH_MM]    Script Date: 11/28/2025 5:29:37 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

--DetentionAtOrigin DetentionAtDestination  
  
       
-- =============================================      
-- Author:  Mahesh Bankar      
-- Create date: 2020-06-16    
-- Description: <Description,,>      
-- =============================================      
CREATE FUNCTION [dbo].[fn_Hours_And_Minutes_To_DD_HH_MM]       
(       
 -- Add the parameters for the function here      
       @ndays float,@nHours float,@nMinutes float  
)      
RETURNS  VARCHAR(100)--@DateDiffer      
AS      
BEGIN      
 -- Declare the return variable here      
   DECLARE @DateDiffer as VARCHAR(500),@DateDifferMin INT;    
   SET @DateDifferMin=0;  
   if(@ndays>0)  
   BEGIN  
  SET @DateDifferMin=((@ndays*24)*60);    
   END  
   if(@nHours>0)  
   BEGIN  
  SET @DateDifferMin=@nHours*60;    
   END  
   if(@nMinutes>0)  
   BEGIN  
  SET @DateDifferMin=@nMinutes;  
   END  
    
 SELECT @DateDiffer=    
 CAST(ABS(@DateDifferMin) / 1440 AS VARCHAR) +     
 ':' + RIGHT('0' + CAST((ABS(@DateDifferMin) % 1440) / 60  AS VARCHAR), 2) +     
 ':' + RIGHT('0' + CAST(ABS(@DateDifferMin) % 60 AS VARCHAR), 2)    
 --FROM   ABS(@DateDifferMin) a    
    
 RETURN  @DateDiffer;      
      
END 
GO


