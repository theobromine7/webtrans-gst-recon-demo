-- ============================================================================
-- A3 client only: add a "To Branch" default (= FTL BRANCH) to the mobile CN
-- page defaults app variable (CN_default_Val_mob).
--
-- CN_default_Val_mob is a JSON object (field key -> default value) read by the
-- Ionic CN entry page. ToBranch is a lookup field, so its default must be an
-- object {"Code": <branch row_id>, "Text": <branch name>} - both parts are
-- required or the config loader drops it.
--
-- The branch row_id is generated per database, so it is resolved here from
-- tbl_branch.branch_id = 'FTL' instead of being hard-coded. The default is
-- added with JSON_MODIFY so the client's other CN defaults are left untouched.
--
-- Run against the A3 database only.
-- ============================================================================
begin try
	declare @sAppVarName varchar(80) = 'CN_default_Val_mob';

	declare @nFtlBranchRowId int = (select max(row_id) from tbl_branch where branch_id = 'FTL');
	declare @sFtlBranchName  varchar(100) = (select max(branch_name) from tbl_branch where branch_id = 'FTL');

	if @nFtlBranchRowId is null begin
		print 'FTL branch (branch_id = ''FTL'') not found; CN_default_Val_mob left unchanged.';
	end
	else if not exists (select 1 from tbl_app_config_var where var_name = @sAppVarName) begin
		print @sAppVarName + ' not found; run the base CN defaults setup first.';
	end
	else begin
		declare @sToBranch nvarchar(300) =
			N'{"Code":"' + cast(@nFtlBranchRowId as varchar(20)) + N'","Text":"' + @sFtlBranchName + N'"}';

		begin transaction;

		update tbl_app_config_var
		set def_value = cast(
				json_modify(
					json_query(iif(isjson(def_value) = 1, def_value, N'{}')),
					'$.ToBranch',
					json_query(@sToBranch)
				) as varchar(4000)),
			updatedate = sysdatetime()
		where var_name = @sAppVarName;

		print @sAppVarName + ' ToBranch default set to ' + @sToBranch;

		commit transaction;
	end;
end try
begin catch
	if @@trancount > 0 rollback transaction;
	throw;
end catch;

go
