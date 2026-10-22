if exists(select 1 from sys.objects where lower(name) = 'rwf_fn_getAppListElmRowId' and type = 'FN')
begin
   drop function rwf_fn_getAppListElmRowId;
end   

go

create function rwf_fn_getAppListElmRowId(  
   @sListName varchar(100), @sElmRef varchar(100)  
)  
returns int  
as  
begin  
   declare @nAppListElmRowId int = 0;
  
   set @nAppListElmRowId = (
		select b.row_id   
		from tbl_app_list_elm b, tbl_app_list a  
		where b.list_elm2app_list = a.row_id  
		and   a.list_ref = @sListName  
		and  b.elm_ref = @sElmRef
   );  
  
   set @nAppListElmRowId = isnull(@nAppListElmRowId,-1);  

   return @nAppListElmRowId;  
end;  

/*  
	Usage notes:

	declare 
		@nGdmLoadingRowId int = dbo.rwf_fn_getAppListElmRowId('GDM_OPS_STATUS','LOADING'),
		@nGdmTypeRegularRowId int = dbo.rwf_fn_getAppListElmRowId('GDM_TYPE','REGULAR_GDM'),
		@nAccTypeVehAgentRowId int = dbo.rwf_fn_getAppListElmRowId('ACCOUNT_TYPES','VEHICLE_AGENT'),
		@nBillReceiptTypeCashRowId int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH1')
	
	select @nGdmLoadingRowId,@nGdmTypeRegularRowId,@nAccTypeVehAgentRowId,@nBillReceiptTypeCashRowId;
	
	select top 5 * from tbl_gdm_head where gdm_status2app_elm = dbo.rwf_fn_getAppListElmRowId('GDM_OPS_STATUS','LOADING') order by row_id desc;
*/