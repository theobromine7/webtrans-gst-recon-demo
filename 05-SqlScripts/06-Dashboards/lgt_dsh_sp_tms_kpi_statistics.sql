  
alter procedure lgt_dsh_sp_tms_kpi_statistics(  
 @nLoggedInBranchRowId int,   
 @nLoggedInUserRowId int,  
 @sDateRange varchar(50)  
)     
as  
begin   
 declare @oFromDate datetime2 = dbo.rwf_fn_getStartDateByMonths(cast(@sDateRange as int)), @oToDate datetime2 = getdate();  
   
 declare @aTmsBaseStatistics table (  
  id varchar(80) primary key,  
  title varchar(500) not null,  
  value int default 0   
 );   
  
   
   
 insert into @aTmsBaseStatistics (id, title, value)  
 values (1,'On time Pickup/dispatch',5)  
 insert into @aTmsBaseStatistics (id, title, value)  
 values (2,'OnTime Delivery',2)  
    insert into @aTmsBaseStatistics (id, title, value)  
 values (3,'Vehicle On Time Reach',5)  
 insert into @aTmsBaseStatistics (id, title, value)  
 values (4,'Vehicle Utilization',2)  
 select * from @aTmsBaseStatistics;  
   
 print concat(cast(getdate() as varchar), ' Debug 02 delivery flow data build completed');   
final_exit:  
   
end;  
  