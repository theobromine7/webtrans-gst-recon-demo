/* [A3-PROD diagnostics] Read what cn_ambiguity_capture has collected.
   Run anytime after reproducing the error in the app. Read-only. sqlcmd -I. */
set nocount on;

;with x as (
    select cast(t.target_data as xml) as xml_data
    from sys.dm_xe_sessions s
    join sys.dm_xe_session_targets t on t.event_session_address = s.address
    where s.name = N'cn_ambiguity_capture' and t.target_name = N'ring_buffer'
)
select
    ev.value('(@timestamp)[1]',               'datetime2')      as event_time_utc,
    ev.value('(data[@name="error_number"]/value)[1]', 'int')    as error_number,
    ev.value('(data[@name="message"]/value)[1]',      'nvarchar(max)') as error_message,
    ev.value('(action[@name="client_app_name"]/value)[1]', 'nvarchar(200)') as app,
    ev.value('(action[@name="username"]/value)[1]',        'nvarchar(200)') as username,
    ev.value('(action[@name="client_hostname"]/value)[1]', 'nvarchar(200)') as host,
    ev.value('(action[@name="session_id"]/value)[1]',      'int')          as spid,
    ev.value('(action[@name="sql_text"]/value)[1]',        'nvarchar(max)') as sql_text
from x
cross apply x.xml_data.nodes('//RingBufferTarget/event') as q(ev)
order by event_time_utc desc;

-- If sql_text shows only "sp_executesql", the inner query string is inside that call's @stmt parameter;
-- it is still visible in the full sql_text value above (widen the column / copy it out).
