/* SWAYAMBHUUAT and A3UAT - add tbl_lr_head.IsFromApp (2026-10-24). Run on each of the two DBs.
   The API's LrHead model now maps IsFromApp (int, 1 = CN created from the mobile app), so the CN
   insert names this column; without it every CN save fails with "Invalid column name 'IsFromApp'".
   Same type as NG_CTS / ONKARTEST (int null). Add-only, nullable, no default: the legacy app's
   inserts are unaffected. Safe to re-run. */
if col_length('dbo.tbl_lr_head', 'IsFromApp') is null
begin
    alter table dbo.tbl_lr_head add IsFromApp int null;
    print 'added tbl_lr_head.IsFromApp';
end
else
    print 'tbl_lr_head.IsFromApp already exists';
go
