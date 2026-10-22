--select * from TBL_CONTACT
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_selectAssignToPerson') and type = 'P')
begin
   drop procedure lgt_sp_selectAssignToPerson;
end

go     
-- lgt_sp_selectAssignToPerson 200,'%vijay%','','',''
CREATE procedure [dbo].[lgt_sp_selectAssignToPerson](                                                            
 @nTopRows int,                                                            
 @sUserSearchText varchar(max)='%%',                                                            
 @sUmbrellaSearchText varchar(30)='',                                                            
 @sExcludeRowIds varchar(2000)='',                                                            
 @sLoginBranchRowId varchar(15)                                                   
 -- ,     @sCustRowId varchar(15)                                                        
                                                             
)                                                             
as                                                            
begin try                                    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                                              
                                                            
   SELECT DISTINCT TOP (@nTopRows)  
       cntct.row_id AS Code,  
       (cntct.fname + ' ' + cntct.lname) AS Text  
FROM TBL_CONTACT cntct
WHERE 
    (@sUserSearchText = '%%' OR
     cntct.fname LIKE '%' + @sUserSearchText + '%' OR
     cntct.lname LIKE '%' + @sUserSearchText + '%' OR
     (cntct.fname + ' ' + cntct.lname) LIKE '%' + @sUserSearchText + '%'
    )
      
goto Normal_Exit;                                
                                
Custom_Error_Exit:                                
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                                
                                
Normal_Exit:                                
                                
end try                                    
begin catch                                     
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                                
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                                
end catch; 