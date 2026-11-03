--Geo Scope
select * from TBL_APP_LIST_ELM a join TBL_APP_LIST b on a.list_elm2app_list=b.row_id  where list_ref='CONTRACT_GEOGRAPHY'

--Charge Apply
select * from TBL_APP_LIST_ELM a join TBL_APP_LIST b on a.list_elm2app_list=b.row_id  where list_ref='CONTRACT_CHARGE_APPLY'

--Gen Unit
select * from TBL_APP_LIST_ELM a join TBL_APP_LIST b on a.list_elm2app_list=b.row_id  where list_ref='GEN_UNITS'

-- Transport Mode
select * from TBL_APP_LIST_ELM a join TBL_APP_LIST b on a.list_elm2app_list=b.row_id  where list_ref='TRANSPORT_MODE'


--Contract StatusS
select * from TBL_APP_LIST_ELM a join TBL_APP_LIST b on a.list_elm2app_list=b.row_id  where list_ref='CONTRACT_STATUS'

    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (998435634, 'Club', 'CLUB', GETDATE(), GETDATE());

	insert into TBL_APP_LIST_ELM (row_id,name,pos,elm_ref,is_default,active,list_elm2app_list,statname,createdate,updatedate,IsNOnGSTItem)
	values 
	(999539279,'Trip',1,'TRIP',0,1,998435634,null,SYSDATETIME(),SYSDATETIME(),null),
	(999539280,'Vehicle',1,'VEHICLE',0,1,998435634,null,SYSDATETIME(),SYSDATETIME(),null),
	(999539281,'Date',1,'DATE',0,1,998435634,null,SYSDATETIME(),SYSDATETIME(),null)

	Alter table tbl_contract_details
	Add club2app_list int Null;
	Alter table tbl_contract_head
	Add effective_date datetime Null;

Alter table tbl_contract_head
Add is_collectiontype Bit Null;
Alter table tbl_contract_head
Add is_deliverytype Bit Null;

Alter table tbl_contract_details
Add collection_type2app_elm int Null;
Alter table tbl_contract_details
Add delivery_type2app_elm int Null;
