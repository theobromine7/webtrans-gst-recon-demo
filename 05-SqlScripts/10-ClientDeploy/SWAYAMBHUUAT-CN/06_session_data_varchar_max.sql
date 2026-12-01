/* SWAYAMBHUUAT - widen s_legacy_session_data.legacy_session_data to varchar(max).

   At login the API (AppDataAccess.getLoginSessionData) stores the whole session
   JSON here. For RCPL on this database the JSON is longer than 8000 characters
   (65 branches + 281 menu components), so the insert failed with
   "String or binary data would be truncated." and every later call read an
   empty session: LoginBranch -1, FinancialYear ''. The CN save then failed in
   LrDataAccess.saveEntityGraphByOrm on FinancialYear.Substring(...) with
   "StartIndex cannot be less than zero."

   Widening only; no data changes. Safe to re-run. */
if exists (select 1 from sys.columns
           where object_id = object_id('dbo.s_legacy_session_data')
             and name = 'legacy_session_data' and max_length <> -1)
begin
	alter table dbo.s_legacy_session_data alter column legacy_session_data varchar(max) null;
	print 'legacy_session_data widened to varchar(max)';
end
else
	print 'legacy_session_data already varchar(max)';
go
