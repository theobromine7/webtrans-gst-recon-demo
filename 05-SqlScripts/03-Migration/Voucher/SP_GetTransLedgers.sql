          
-- =============================================            
-- Author:  <Author,,Name>            
-- Create date: <Create Date,,>            
-- Description: <Description,,>            
-- =============================================            
alter PROCEDURE [dbo].[SP_GetTransLedgers]            
 --@FilterBranch  as dbo.FilterBranch readonly,@AccessClassName varchar(100)             
 @aclsrow_id int,@FilterBranch  int ,@Bus_Acc int             
             
AS            
BEGIN            
            
 SET NOCOUNT ON;            
             
              
               
      BEGIN            
   select * from TBL_LEDGERS with (nolock)  ORDER BY sub_name   
      end              
            
             
END 