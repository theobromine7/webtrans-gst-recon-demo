insert into TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate) values (998435583, 'Item Nature', 'ITEM_NATURE', SYSDATETIME(),null)
	insert into TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem) 
	values (999539043, 'Goods', 1, 'GOODS', 0, 1, 998435583, null, SYSDATETIME(), null,null)
	insert into TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem) 
	values (999539045, 'Capital', 1, 'CAPITAL', 0, 1, 998435583, null, SYSDATETIME(), null,null)
	insert into TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem) 
	values (999539045, 'Service', 1, 'SERVICE', 0, 1, 998435583, null, SYSDATETIME(), null,null)

	insert into TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem) 
	values (999539051, 'Revenue', 1, 'REVENUE', 0, 1, 998435583, null, SYSDATETIME(), null,null)

	select * from TBL_APP_LIST_ELM a join TBL_APP_LIST b on a.list_elm2app_list=b.row_id  where list_ref='ITEM_NATURE'

	select * from TBL_APP_LIST_ELM where row_id=999539050

	 
	insert into TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem) 
	values (999539046, 'Automobile Part', 1, 'AUTOMOBILEPART', 0, 1, 268435484, null, SYSDATETIME(), null,null)

	-- Step 1: Set the current default (1) to 0 for the given row
UPDATE TBL_APP_LIST_ELM
SET is_default = 0
WHERE row_id = 268435573;

-- Step 2: Set another row (the one that currently has isdefault = 0) to 1
UPDATE TBL_APP_LIST_ELM
SET active = 1
WHERE row_id = 268435573

update TBL_APP_LIST_ELM
set active = 1 where row_id = 268435574

update TBL_APP_LIST_ELM
set active = 0 where row_id = 268436523

update TBL_APP_LIST_ELM
set is_default = 1 where row_id = 268436523