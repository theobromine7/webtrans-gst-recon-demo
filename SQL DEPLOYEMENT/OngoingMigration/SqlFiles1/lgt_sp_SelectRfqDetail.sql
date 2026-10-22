

IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectRfqDetail') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectRfqDetail;
END
GO


create procedure [dbo].[lgt_sp_SelectRfqDetail] (                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000),              
 @sLoginBranchRowId int   =0           
) 
as                      
begin try  
               
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      declare @vehicle_status2app_elm int;  
 select top (@nTopRows) 
 ROW_NUMBER()over(order by (select 1))as SrNo,bc.row_id as Code ,bc.cust_name as Text,bc.email_id as Email   ,0 Checks                      
     from TBL_BUS_CUST bc                                       
     where bc.bc_type2app_elm in (                                      
     select row_id from TBL_APP_LIST_ELM where elm_ref in('OTHER_VENDOR','VEHICLE_AGENT'))  and   bc.bc_status2app_elm=268435547 
	  order by cust_name      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;   