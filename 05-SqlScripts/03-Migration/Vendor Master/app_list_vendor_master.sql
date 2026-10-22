insert into tbl_app_list (row_id, name, list_ref, createdate, updatedate) values (998435608,'Bank','BANK',SYSDATETIME(),null)
insert into TBL_APP_LIST_ELM (row_id, name, pos,elm_ref, is_default, active, list_elm2app_list, statname,createdate,updatedate,IsNOnGSTItem)
values
(999539111,'Kotak',1,'KOTAK',0,1,998435608,null,SYSDATETIME(),null,null),
(999539112,'SBI',2,'SBI',0,1,998435608,null,SYSDATETIME(),null,null),
(999539113,'Union',3,'UNION',0,1,998435608,null,SYSDATETIME(),null,null),
(999539114,'Icici',4,'ICICI',0,1,998435608,null,SYSDATETIME(),null,null)

insert into TBL_APP_LIST_ELM (row_id, name, pos,elm_ref, is_default, active, list_elm2app_list, statname,createdate,updatedate,IsNOnGSTItem)
values
(999539183,'dr.',1,'debit',0,1,998435603,null,SYSDATETIME(),null,null)