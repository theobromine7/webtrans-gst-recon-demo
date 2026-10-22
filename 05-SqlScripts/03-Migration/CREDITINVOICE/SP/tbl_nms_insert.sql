
 if not exists (select 1 from tbl_nms where tbl_id=1001)
begin
insert into tbl_nms (tbl_id, name, type,attr_type,group_cat,comment)
values(1001,'CHALLEN_HEAD_SALES',0,0,'Auto Trans','Tables created for new sales cash invoice angular')
end

 if not exists (select 1 from tbl_nms where tbl_id=1002)
begin
insert into tbl_nms (tbl_id, name, type,attr_type,group_cat,comment)
values(1002,'CHALLEN_DETAILS_SALES',0,0,'Auto Trans','Tables created for new sales cash invoice angular')
end

if not exists (select 1 from tbl_nms where tbl_id=18)
begin
insert into tbl_nms (tbl_id, name, type,attr_type,group_cat,comment)
values(18,'tbl_trip',0,0,'Auto Trans','Tables created for new tbl_trip angular')
end