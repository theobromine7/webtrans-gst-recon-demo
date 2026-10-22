--exec [lgt_sp_SelectPincodeP2P]                 
-- @nTopRows =200,                  
-- @sUserSearchText='%4%',                  
-- @sUmbrellaSearchText=''
--========================================================================
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectPincodeP2P') and type = 'P')
begin
   drop procedure lgt_sp_SelectPincodeP2P;
end

go
create procedure [dbo].[lgt_sp_SelectPincodeP2P] (                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30) , 
 @sExcludeRowIds varchar(2000)  =''
)                  
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      declare @branch_type2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, pincode as [Text], 
  [name] as area
  from TBL_AREA   
  
  where       
     pincode like @sUserSearchText        
  order by pincode      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;   

--------------------------------------------------------------------------------------------------------------------
