   


   if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectLedgerForBranchMaster' and type = 'P')
   begin
      drop procedure lgt_sp_SelectLedgerForBranchMaster;
   end
   
   go
      --            lgt_sp_SelectLedgerForBranchMaster 100,'%%','',0


   
   create procedure [dbo].lgt_sp_SelectLedgerForBranchMaster  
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
     l.row_id as Code, l.sub_name as Text from tbl_ledgers  l
	 
	 left join TBL_MAINGROUP mg on mg.row_id = l.ledgers2maingroup
     where       
        l.sub_name like @sUserSearchText and mg.groupname like '%Cash in hand%'   
     order by sub_name      
   goto Normal_Exit;                  
                     
   Custom_Error_Exit:                  
    raiserror (@sCustomErrMsg, 0, 0) with nowait;          
                      
   Normal_Exit:        
                   
   end try                      
   begin catch                       
    select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
    raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
   end catch;
   
   
   