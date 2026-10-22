if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_Get_legacy_session_data') and type = 'P')
begin
   drop procedure lgt_sp_Get_legacy_session_data;
end
go

-- select * from s_legacy_session_data ORDER BY 1 DESC 
---  lgt_sp_Get_legacy_session_data  '361EFD3F-4CAE-4082-A3C5-8591D07D4E54'
create procedure  lgt_sp_Get_legacy_session_data
@legacy_session_id nvarchar(500)
as 
begin 

select legacy_session_data from s_legacy_session_data where legacy_session_id = @legacy_session_id

end 