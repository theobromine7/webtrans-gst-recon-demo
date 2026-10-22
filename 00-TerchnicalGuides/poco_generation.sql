select *,
   concat('[DBColumn("', column_name,'")]','#','public ', poco_data_type,' PocoFieldName', 
   cast(column_order as varchar),' { get; set; }') as code_line   
from (
select 
   schema_name(tab.schema_id) as schema_name, lower(tab.name) as table_name, 
    col.column_id as column_order,  col.object_id, lower(col.name) as column_name, 
    t.name as data_type,col.max_length, col.precision,
   case 
      when col.name like '%2%' then 'ObjectReference'    
      when t.name = 'int' then 'int'
      when t.name like 'date%' then 'DateTime?'
      when t.name = 'float' then 'Double?'
      when t.name = 'varchar' then 'string'
      when t.name = 'bit' then 'Boolean'
   end as poco_data_type
from sys.tables as tab
    inner join sys.columns as col
      on tab.object_id = col.object_id
    left join sys.types as t
      on col.user_type_id = t.user_type_id
where tab.name in ('tbl_lr_head','tbl_lr_details','tbl_lr_charges')
) core_qry
order by schema_name, table_name, column_order;


select b.name as table_name, a.name as column_name, t.name
from sys.columns a, sys.objects b, sys.types t
where a.object_id = b.object_id
and   a.user_type_id = t.user_type_id
and   b.type = 'U'
and   lower(a.name) like '%dist%';