insert into tbl_app_list (row_id, name, list_ref, createdate, updatedate)
values(998435607,'Cust Entity','CUST_ENTITY',SYSDATETIME(),null)
insert into tbl_app_list (row_id, name, list_ref, createdate, updatedate)
values(998435605,'Driver_Doctype','DRIVER_DOCTYPE',SYSDATETIME(),null)
insert into TBL_APP_LIST_ELM(row_id, name, pos,elm_ref, is_default,active,list_elm2app_list,statname,createdate,updatedate,IsNOnGSTItem)
values
(999539107,'MNS',1,'MNS',0,1,998435607,null,SYSDATETIME(),null,null),
(999539108,'Domestic',2,'DOMESTIC',0,1,998435607,null,SYSDATETIME(),null,null)

insert into TBL_APP_LIST_ELM(row_id, name, pos,elm_ref, is_default,active,list_elm2app_list,statname,createdate,updatedate,IsNOnGSTItem)
values
(999539103,'Aadhar Card',1,'AADHAAR CARD',0,1,998435605,null,SYSDATETIME(),null,null),
(999539104,'Driving License',2,'DRIVING LICENSE',0,1,998435605,null,SYSDATETIME(),null,null),
(999539105,'Pan Card',3,'PAN CARD',0,1,998435605,null,SYSDATETIME(),null,null),
(999539106,'Passport Details',4,'PASSPORTDETAILS',0,1,998435605,null,SYSDATETIME(),null,null)

insert into TBL_APP_LIST_ELM(row_id, name, pos,elm_ref, is_default,active,list_elm2app_list,statname,createdate,updatedate,IsNOnGSTItem)
values
(999539109,'cr.',1,'credit',0,1,998435603,null,SYSDATETIME(),null,null),
(999539110,'dr.',2,'debit',0,1,998435603,null,SYSDATETIME(),null,null)