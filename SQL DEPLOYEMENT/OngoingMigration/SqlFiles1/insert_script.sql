insert into tbl_app_list (row_id, name, list_ref, createdate, updatedate)
values(998435613,'Cust Entity','CUST_ENTITY',SYSDATETIME(),null)
insert into TBL_APP_LIST_ELM(row_id, name, pos,elm_ref, is_default,active,list_elm2app_list,statname,createdate,updatedate,IsNOnGSTItem)
values
(999539136,'MNS',1,'MNS',0,1,998435613,null,SYSDATETIME(),null,null),
(999539137,'Domestic',2,'DOMESTIC',0,1,998435613,null,SYSDATETIME(),null,null)