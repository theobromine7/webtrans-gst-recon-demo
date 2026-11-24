if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectLr_Offloading') and type = 'P')
begin
   drop procedure lgt_sp_SelectLr_Offloading;
end
go
 
create procedure lgt_sp_SelectLr_Offloading  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000)             
)
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';              
       
 select top (@nTopRows)                  
  h.row_id as Code, convert(varchar(100), h.lr_id) as Text 
 from tbl_lr_head h
 where convert(varchar(100), h.lr_id) like @sUserSearchText        
 order by convert(varchar(100), h.lr_id)
goto Normal_Exit;   
                
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;          
                   
Normal_Exit:        
                
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;
go