  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectTransporterMulti') and type = 'P')
begin
   drop procedure lgt_sp_SelectTransporterMulti;
end
go  
 -- exec [lgt_sp_SelectTransporterMulti] 200,'%','','',1268436529
Create procedure [dbo].[lgt_sp_SelectTransporterMulti]        
(                        
 @nTopRows int,                        
 @sUserSearchText varchar(30),                        
 @sUmbrellaSearchText varchar(30),                        
 @sExcludeRowIds varchar(2000) ,                 
 @LoginUserRowId  int =0 ,
 @ExcludeCode VARCHAR(max) = ''
)      
                   
as                            
begin try                            
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                    
  
--  ----------------  TRANSPORTER USER -----------------------------------
--declare @nTransporter int =-1, @nIsTransporter int=0;
-- select @nTransporter=c.user2bus_cust, @nIsTransporter=1 from TBL_USER_ROLE a 
--	join TBL_USER_ROLE_MAPPING b on a.row_id = b.user_role_map2user_role 
--	join tbl_user c on b.user_role_map2user = c.row_id
--	where a.role='Transporter' and b.user_role_map2user = @LoginUserRowId
--set @nTransporter=isnull(@nTransporter,-1);
-----------------------------------------------------------------------------

--if (@nIsTransporter > 0) begin 
--	  select  row_id as Code, cust_name as Text from TBL_BUS_CUST                        
--	  where  bc_type2app_elm=268435514 and  row_id = @nTransporter   order by cust_name         
-- end
-- else begin
	  select  row_id as Code, cust_name as Text from TBL_BUS_CUST                        
	  where  
	    (
    ISNULL(@ExcludeCode, '') = '' 
    OR row_id NOT IN (
        SELECT TRY_CAST(items AS INT) FROM dbo.Split(@ExcludeCode, ',')
        WHERE ISNUMERIC(items) = 1
    )
) and bc_type2app_elm=268435514 and cust_name like @sUserSearchText    order by cust_name  
 --end
            
goto Normal_Exit;         
                      
Custom_Error_Exit:                        
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                
                         
Normal_Exit:              
                      
end try                            
begin catch                             
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                        
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                        
end catch;