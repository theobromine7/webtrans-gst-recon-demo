/* tbl_vmaster */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_vmaster'
	and   lower(a.name) = 'upload_directory'
)
begin
	alter table tbl_vmaster 
		add upload_directory varchar(max) null;	
	print 'new column `upload_directory` added in table tbl_vmaster';	
end else
	print 'The column `upload_directory` already present in table tbl_vmaster';	

	--
	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_vmaster'
	and   lower(a.name) = 'IsFundSettlement'
)
begin
	alter table tbl_vmaster 
		add IsFundSettlement int null;	
	print 'new column `IsFundSettlement` added in table tbl_vmaster';	
end else
	print 'The column `IsFundSettlement` already present in table tbl_vmaster';	

--	ALTER TABLE TBL_VMASTER
--DROP CONSTRAINT constraint_seriesid;
	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_VOUCHER_DETAIL'
	and   lower(a.name) = 'unique_code'
)
begin
	alter table TBL_VOUCHER_DETAIL 
		add unique_code int null;	
	print 'new column `unique_code` added in table TBL_VOUCHER_DETAIL';	
end else
	print 'The column `unique_code` already present in table TBL_VOUCHER_DETAIL';	

--
	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_REFERENCE'
	and   lower(a.name) = 'unique_code'
)
begin
	alter table TBL_REFERENCE 
		add unique_code int null;	
	print 'new column `unique_code` added in table TBL_REFERENCE';	
end else
	print 'The column `unique_code` already present in table TBL_REFERENCE';	

	--ref_vch_no2vmaster
	
	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_REFERENCE'
	and   lower(a.name) = 'ref_vch_no2vmaster'
)
begin
	alter table TBL_REFERENCE 
		add ref_vch_no2vmaster int null;	
	print 'new column `ref_vch_no2vmaster` added in table TBL_REFERENCE';	
end else
	print 'The column `ref_vch_no2vmaster` already present in table TBL_REFERENCE';



	--

	-- Applist for tbl_app_list
IF NOT EXISTS (SELECT 1 FROM tbl_app_list WHERE name = 'VOUVHER_TYPE_Account')
BEGIN
    INSERT INTO tbl_app_list (row_id, name, list_ref, createdate, updatedate)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'VOUVHER_TYPE_Account', 'VOUVHER_TYPE_Account', NULL, NULL
    FROM tbl_app_list;
END


-- Insert Credit   TBL_APP_LIST_ELM
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'Credit' and list_elm2app_list=(SELECT row_id FROM tbl_app_list WHERE name = 'VOUVHER_TYPE_Account'))
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'Credit', 1, 'Credit', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VOUVHER_TYPE_Account'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END
--debit
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'Debit' and list_elm2app_list=(SELECT row_id FROM tbl_app_list WHERE name = 'VOUVHER_TYPE_Account'))
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'Debit', 1, 'Debit', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VOUVHER_TYPE_Account'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END

--VOUVHER_TYPE_Account


EXEC lgt_sp_AddColumnIfNotExists 'TBL_VMASTER','vmaster_Approval2user','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_VMASTER','Vmaster_Approval2app_elm','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_VMASTER','Approval_dt','DATETIME',0;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_REFERENCE','ledger2referance','INT',0;








