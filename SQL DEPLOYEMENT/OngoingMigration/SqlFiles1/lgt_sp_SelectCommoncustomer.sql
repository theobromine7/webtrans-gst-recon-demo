if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectCommoncustomer') and type = 'P')
begin
   drop procedure lgt_sp_SelectCommoncustomer;
end

go

--lgt_sp_SelectCommoncustomer '200','%WEST END ENGINEERS__%','','','268435724'  
  
--lgt_sp_SelectCommoncustomer '200','%WEST END ENGINEERS__%','','','268435724'    
CREATE procedure [dbo].[lgt_sp_SelectCommoncustomer]     
(          
 @nTopRows int,          
 @sUserSearchText varchar(30),          
 @sUmbrellaSearchText varchar(30),          
 @sExcludeRowIds varchar(2000),          
 @sLoginBranchRowId varchar(15)            
)          
as              
begin try              
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';          
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);           
           
 select coreqry.* from           
 (          
 select top (@nTopRows)          
  a.row_id as Code, a.cust_name as Text      
 from TBL_BUS_CUST a, tbl_app_list_elm d          
 where       
 --a.row_id = c.wrkng_cntact2contact          
 --and   c.wrk_branch2branch = b.row_id          
   a.bc_type2app_elm = d.row_id          
 and   (d.elm_ref = 'CORPORATE_CUSTOMER' or  d.elm_ref = 'WALK-IN_ENQ.')         
  and   1 = case              
     when @sUserSearchText = '%' then 1              
     when a.cust_name like @sUserSearchText then 1    
   when a.row_id like @sUserSearchText then 1    
     else 0              
    end          
 ) coreqry          
 --where coreqry.Text like @sUserSearchText          
 order by coreqry.Text          
           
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


