if exists(select 1 from sys.objects where lower(name) = lower('SP_SaveTripResponse') and type = 'P')
begin
   drop procedure SP_SaveTripResponse;
end

go         
    
CREATE PROCEDURE SP_SaveTripResponse        
    @LhsNo VARCHAR(50),        
    @Status VARCHAR(max),        
    @TripId VARCHAR(50) = null       
AS        
BEGIN        
    SET NOCOUNT ON;   
 declare @status1 varchar(max);       
 set @status1 =case when len(@Status)>8 then 'Fail' else @Status end       
    UPDATE TBL_LHS_HEAD        
    SET         
        api_status = @status1,         
        trip_id = @TripId,  
  Reason=@Status       
    WHERE lhs_no = @LhsNo;   
        
END; 