set quoted_identifier on 
 
-- select * from tbl_ledgers
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_Select_ChargeHead_MathadiContract' and type = 'P')
begin
   drop procedure lgt_sp_Select_ChargeHead_MathadiContract;
end

go
   --            lgt_sp_Select_ChargeHead_MathadiContract 100,'%%','',0

create procedure lgt_sp_Select_ChargeHead_MathadiContract  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000),            
 @sLoginBranchRowId int =0            
)
             
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  

 select top (@nTopRows)                  
  row_id as Code, title as Text from TBL_CHRG_HEAD     
  
  where      
  
   row_id in(268435596,268435602) and
     title like @sUserSearchText 
	
  order by title      

goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;          
                   
Normal_Exit:        
                
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;





--    select * from TBL_CHRG_HEAD where title  like 'Lo'




