/* [A3 PROD gap fix — 2026-11-30] Mobile/Angular login auth proc.
   The API's AuthDataAccess.Getuser() calls lgt_sp_getUserCred to look up the user by login_id.
   It was present on WEBTRANS_A3UAT but was never scripted into the A3 package, so A3 live did not
   have it: ExecuteReader threw, Getuser() swallowed the exception and returned an empty User, and
   the login reported the misleading "User not found." (the RCPL user row itself exists on live).
   SELECT-only, depends only on TBL_USER. Verbatim from A3 UAT. Idempotent (drop + create).
   Run before 06_login_rcpl.sql. sqlcmd -I. */
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_getUserCred') is not null drop procedure dbo.[lgt_sp_getUserCred];
go
create procedure lgt_sp_getUserCred(
 @nUserId nvarchar(500) = null
)
as
begin try
declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';
select *
from TBL_USER
where login_id = @nUserId;
end try
begin catch
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;
go
