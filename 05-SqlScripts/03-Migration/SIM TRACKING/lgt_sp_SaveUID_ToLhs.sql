IF EXISTS (
    SELECT 1 FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_SaveUID_ToLhs') AND type = 'P'
)
DROP PROCEDURE lgt_sp_SaveUID_ToLhs;
GO

CREATE PROCEDURE lgt_sp_SaveUID_ToLhs  
(  
    @LhsNo VARCHAR(max),  
    @Uid VARCHAR(max),  
 @carrier  VARCHAR(max) =null  
  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    DECLARE @lhsrowid INT;  
    SELECT @lhsrowid = row_id FROM TBL_LHS_HEAD WHERE lhs_no = @LhsNo;  
  update   TBL_LHS_HEAD set trip_id=@Uid  ,carrier=@carrier  WHERE lhs_no = @LhsNo;  
  
      
END  
GO

