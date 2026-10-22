



INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
VALUES ((select max(row_id)+1 from TBL_APP_LIST), 'Priority_OpsStatus', 'PRIORITY_OPSSTATUS', GETDATE(), GETDATE());
select * from TBL_APP_LIST where name='Priority_OpsStatus'





INSERT INTO TBL_APP_LIST_ELM
(
    row_id,name, pos,elm_ref,is_default,active,list_elm2app_list, statname,createdate,updatedate,IsNOnGSTItem
)
VALUES

((select max(row_id)+1 from TBL_APP_LIST_ELM), 'Normal', 1, 'NORMAL', 0, 1,998435579, NULL, GETDATE(), GETDATE(), 0),
((select max(row_id)+2 from TBL_APP_LIST_ELM), 'Medium', 2, 'MEDIUM', 0, 1,998435579, NULL, GETDATE(), GETDATE(), 0),
((select max(row_id)+3 from TBL_APP_LIST_ELM), 'High', 3, 'HIGH', 0, 1,998435579, NULL, GETDATE(), GETDATE(), 0);


INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
VALUES ((SELECT MAX(row_id) + 1 FROM TBL_APP_LIST), 'JobTypes', 'JOB_TYPES', GETDATE(), GETDATE());

-- Verify inserted record
SELECT * FROM TBL_APP_LIST WHERE name = 'JobTypes';
SELECT * FROM TBL_APP_LIST_ELM WHERE list_elm2app_list=998435580;


INSERT INTO TBL_APP_LIST_ELM
(
    row_id,name, pos,elm_ref,is_default,active,list_elm2app_list, statname,createdate,updatedate,IsNOnGSTItem
)
VALUES

((select max(row_id)+1 from TBL_APP_LIST_ELM), 'ENGINE', 1, 'ENGINE', 0, 1,998435580, NULL, GETDATE(), GETDATE(), 0),
((select max(row_id)+2 from TBL_APP_LIST_ELM), 'GENERAL', 2, 'GENERAL', 0, 1,998435580, NULL, GETDATE(), GETDATE(), 0),
((select max(row_id)+3 from TBL_APP_LIST_ELM), 'ELECTRICAL', 3, 'ELECTRICAL', 0, 1,998435580, NULL, GETDATE(), GETDATE(),0),
((select max(row_id)+4 from TBL_APP_LIST_ELM), 'PAINT', 4, 'PAINT', 0, 1,998435580, NULL, GETDATE(), GETDATE(),0);



