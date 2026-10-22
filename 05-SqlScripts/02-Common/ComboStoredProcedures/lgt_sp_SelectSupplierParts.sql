-- lgt_sp_SelectSupplierParts  500,'%','%%','',''      
CREATE procedure lgt_sp_SelectSupplierParts (                              
 @nTopRows int,                              
 @sUserSearchText varchar(30),                              
 @sUmbrellaSearchText varchar(30),                              
 @sExcludeRowIds varchar(2000),        
 @nPartyRowId int = 0                   
)                              
as                                  
begin try              
                           
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                              
               
  select --top (1500)          
  row_id as Code, part_no as Text,         
  discription part_discription ,        
  part_no2bus_cust partyRowId          
  from TBL_PART_MASTER          
  where       
  (part_no2bus_cust=0 or part_no2bus_cust=@nPartyRowId)   and      
   (part_no like @sUmbrellaSearchText+'%' )  or      
   (discription like @sUmbrellaSearchText+'%' )        
              
          
goto Normal_Exit;                              
                              
Custom_Error_Exit:                              
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                              
                              
Normal_Exit:                              
                              
end try                                  
begin catch                                   
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                              
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                              
end catch;