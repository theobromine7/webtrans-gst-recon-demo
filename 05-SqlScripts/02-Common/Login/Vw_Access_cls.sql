if exists(select 1 from sys.objects where  lower(name) = 'vw_access_cls' and lower(type) = 'V')
begin
	drop view vw_access_cls;
end

go
                                  
   
create view vw_access_cls      
as      
select row_id,title from tbl_access_class; 