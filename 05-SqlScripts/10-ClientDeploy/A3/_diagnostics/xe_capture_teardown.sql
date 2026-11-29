/* [A3-PROD diagnostics] Stop and remove cn_ambiguity_capture. Run when done. sqlcmd -I. */
if exists (select 1 from sys.dm_xe_sessions where name = N'cn_ambiguity_capture')
    alter event session [cn_ambiguity_capture] on server state = stop;
if exists (select 1 from sys.server_event_sessions where name = N'cn_ambiguity_capture')
    drop event session [cn_ambiguity_capture] on server;
print 'cn_ambiguity_capture stopped and dropped.';
