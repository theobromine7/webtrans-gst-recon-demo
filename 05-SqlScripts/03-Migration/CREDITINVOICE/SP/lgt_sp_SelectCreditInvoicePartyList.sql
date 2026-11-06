if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectCreditInvoicePartyList') and type = 'P')
begin
   drop procedure lgt_sp_SelectCreditInvoicePartyList;
end

go

 -- exec  [lgt_sp_SelectCreditInvoicePartyList] 20,'minda%','','',268436064 
CREATE procedure [dbo].[lgt_sp_SelectCreditInvoicePartyList] (                      
 @nTopRows int,                      
 @sUserSearchText varchar(30),                      
 @sUmbrellaSearchText varchar(30)='',                      
 @sExcludeRowIds varchar(2000)='',                  
 @sLoginBranchRowId int                  
)                      
as                          
begin try                          
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                      
      declare @tStatus int, @nCorporate int, @nWalkin int; 
	  
	select @nCorporate=dbo.rwf_fn_getAppListElmRowId( 'ACCOUNT_TYPES','CORPORATE_CUSTOMER')  
	select @nWalkin=dbo.rwf_fn_getAppListElmRowId( 'ACCOUNT_TYPES','WALK-IN_ENQ.')  
 
 declare @ControllingBrWiseLR  int, @LoginBranchControlingbranch int;                                                                     
	select @ControllingBrWiseLR = cast( def_value as int) from tbl_app_config_var  with(nolock)   where var_name='ControllingBrWiseLR_inCS'   
if @ControllingBrWiseLR =1                                                                    
	begin                                                                    
		select @LoginBranchControlingbranch = isnull(rep_branch2branch,0) from tbl_branch with(nolock)  where row_id = @sLoginBranchRowId                                                                    
	end  else begin set @LoginBranchControlingbranch=-1  end   
         
select top(@nTopRows)
       a.cust_name as Text,
       a.row_id as Code,
       a.Bill_Report_Name as PrintPath,
       a.bill_report_path as BillReportPath,
       a.note as alias,
       a.note as address,
       isnull(DefaultAddress.AddressCode,-1) as AddressCode,
       isnull(DefaultAddress.AddressText,'') as AddressText,
       isnull(DefaultAddress.SCode,-1) as SCode,
       isnull(DefaultAddress.SText,'') as SText,
       isnull(DefaultAddress.GSTNO,'') as GSTNO
from tbl_bus_cust a  with(nolock) 
left join tbl_branch CB  with(nolock)    on CB.row_id = a.billing_station2branch
outer apply
(
    select top (1)
           Ad.row_id as AddressCode,
           isnull(Ad.line1,'') as AddressText,
           St.row_id as SCode,
           isnull(St.state_name,'') as SText,
           isnull(Ad.gst_no,'') as GSTNO
    from TBL_ADDRESS Ad with(nolock)
    left join TBL_STATE St with(nolock) on St.row_id = Ad.address2state
    where Ad.address2bus_cust = a.row_id
    order by isnull(Ad.isprimary,0) desc, Ad.row_id asc
) DefaultAddress

where  
   ( (case when @ControllingBrWiseLR =1 and isnull(a.billing_station2branch,0) <> 0 then    CB.rep_branch2branch   else -1 end) = @LoginBranchControlingbranch
				OR (case when isnull(a.billing_station2branch,0) <> 0 then    a.billing_station2branch  else @sLoginBranchRowId end) = @sLoginBranchRowId)
    and   ( a.bc_type2app_elm = @nCorporate)  
     and  (@sUserSearchText = '%' or  a.cust_name like @sUserSearchText )       
              
goto Normal_Exit;                      
                      
Custom_Error_Exit:                      
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
                      
Normal_Exit:                      
                      
end try                          
begin catch                           
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                      
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                      
end catch;       
