 if exists(select 1 from sys.objects where lower(name) = lower('Revert_Firstmile_Failuer_Consoledate') and type = 'P')
begin
   drop procedure Revert_Firstmile_Failuer_Consoledate;
end

go         
  
CREATE procedure Revert_Firstmile_Failuer_Consoledate         
-- Revert_DRS_Failuer_Consoledate '809294067','Insert',''      
@row_id int ,    
@mode varchar(max)=null ,    
@lr_row_id  varchar(max)=null      
as          
begin          
  if @mode='Insert_dontdelete'     
  begin    
		delete from TBL_Fisrtmile_HEAD where row_id = @row_id
		          
          
		delete from TBL_FIRSTMILE_DET where fm_det2fm_head=@row_id          
  end      
      
    
          
end    
    