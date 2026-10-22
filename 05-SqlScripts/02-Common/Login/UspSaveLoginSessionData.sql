  
                  
  if exists (select 1 from sys.all_objects where lower(name) = lower('UspSaveLoginSessionData') and type = 'P')
	drop procedure UspSaveLoginSessionData;

go	                         
     
CREATE PROCEDURE [dbo].[UspSaveLoginSessionData]      
    @Session_id NVARCHAR(MAX),      
    @JsonData NVARCHAR(MAX)      
AS      
BEGIN      
Declare @cnt as int=0      
set @cnt=(select count(*) from s_legacy_session_data where legacy_session_id=@Session_id)      
  if @cnt=0      
      begin      
        INSERT INTO s_legacy_session_data VALUES (@Session_id, @JsonData);      
      end       
  else       
      begin      
   update s_legacy_session_data set legacy_session_data=@JsonData where legacy_session_id=@Session_id      
   end       
END;      
      
      