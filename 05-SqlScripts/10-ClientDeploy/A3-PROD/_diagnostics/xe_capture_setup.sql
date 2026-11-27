/* [A3-PROD diagnostics] Capture the exact statement behind "Ambiguous column name" (209)
   or "Invalid column name" (207) in WEBTRANS_A3, so we can see the real ORM-generated query
   (the "Error in 'Base'" load) and decide remove-column vs qualify.

   Server-scoped Extended Events session (needs sysadmin / ALTER ANY EVENT SESSION; A3webtrans has it).
   Ring-buffer target (no filesystem path needed). Low overhead: fires only on 207/209 in this DB.
   Run with sqlcmd -I on the live server. Start it, reproduce the error in the app, then read with
   xe_capture_read.sql. Remove it with xe_capture_teardown.sql when done. */

if exists (select 1 from sys.server_event_sessions where name = N'cn_ambiguity_capture')
    drop event session [cn_ambiguity_capture] on server;
go

create event session [cn_ambiguity_capture] on server
add event sqlserver.error_reported(
    action(
        sqlserver.sql_text,          -- the batch / sp_executesql text that failed
        sqlserver.database_name,
        sqlserver.client_app_name,
        sqlserver.client_hostname,
        sqlserver.username,
        sqlserver.session_id,
        sqlserver.tsql_stack
    )
    where (
        ( [error_number] = 209 or [error_number] = 207 )
        and [sqlserver].[database_name] = N'WEBTRANS_A3'
        and [sqlserver].[is_system] = 0
    )
)
add target package0.ring_buffer(set max_memory = 8192, max_events_limit = 200)
with (max_dispatch_latency = 5 seconds, startup_state = on, track_causality = on);
go

alter event session [cn_ambiguity_capture] on server state = start;
go

print 'cn_ambiguity_capture started on ' + @@servername + ' / WEBTRANS_A3 (errors 207 & 209).';
select es.name,
       case when exists (select 1 from sys.dm_xe_sessions d where d.name = es.name) then 'running' else 'stopped' end as running_state
from sys.server_event_sessions es where es.name = N'cn_ambiguity_capture';
go
