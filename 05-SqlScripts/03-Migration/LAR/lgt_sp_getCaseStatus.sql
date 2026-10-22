if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getCaseStatus') and type = 'P')
begin
   drop procedure lgt_sp_getCaseStatus;
end

go

          
      
                
Create proc lgt_sp_getCaseStatus    
as    
begin    
select statusID as Code,status as Text from CaseStatus with(nolock)    
end


