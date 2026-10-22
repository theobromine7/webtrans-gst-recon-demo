/* 
	Date			: 01-11-2023
	SP Name		: rwf_sp_getLegacySessionData
	Description	: Get legacy session data from common DB (it got saved after login process completes)
*/
if exists(select 1 from sys.objects where lower(name) = 'rwf_sp_getLegacySessionData' and type = 'P')
begin
   drop procedure rwf_sp_getLegacySessionData;
end

go

create procedure rwf_sp_getLegacySessionData(
	@sLegacySessionId varchar(200)
)	
as 
begin  
	select legacy_session_id, legacy_session_data		
	from s_legacy_session_data
	where legacy_session_id = @sLegacySessionId;
end

go

/*
exec rwf_sp_getLegacySessionData @sLegacySessionId = 'fshdjgkhg787878787';

go
*/

  

