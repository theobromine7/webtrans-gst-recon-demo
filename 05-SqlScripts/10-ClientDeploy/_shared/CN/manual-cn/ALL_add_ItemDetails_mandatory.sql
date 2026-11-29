/* All 4 client DBs - add "ItemDetails" (= at least one item line) to CN_mandatory_flds_mob (2026-10-24).
   The app now checks "at least one item line" only when this key is in the list. The lists seeded
   earlier today did not have it, so without this the check would silently stop on these DBs.
   Only prepends the key when missing; the rest of the client's list is left as it is.
   To let a client save a CN without items, remove "ItemDetails" from its list. Run with sqlcmd -I. */
set nocount on;
update tbl_app_config_var
   set def_value = stuff(ltrim(def_value), 1, 1, '["ItemDetails",'), updatedate = getdate()
 where var_name = 'CN_mandatory_flds_mob'
   and ltrim(def_value) like '[[]%'
   and def_value not like '%"ItemDetails"%';
print 'rows updated: ' + cast(@@rowcount as varchar);
go
