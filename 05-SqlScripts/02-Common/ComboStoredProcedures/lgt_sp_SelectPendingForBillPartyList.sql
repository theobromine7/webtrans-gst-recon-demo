if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectPendingForBillPartyList') and type = 'P')
begin
   drop procedure lgt_sp_SelectPendingForBillPartyList;
end

go





-- exec [lgt_sp_SelectPendingForBillPartyList] 200,'%','%','',268436333

Create OR ALTER procedure [dbo].[lgt_sp_SelectPendingForBillPartyList] (                      
 @nTopRows int,                      
 @sUserSearchText varchar(30),                      
 @sUmbrellaSearchText varchar(30),                      
 @sExcludeRowIds varchar(2000),                  
 @sLoginBranchRowId int                  
)                      
as                          
begin try                          
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                      
      declare @tStatus int;                
    
         
	select top(@nTopRows) 
	a.cust_name as Text,
	a.row_id as Code, 
	isnull(Note,'') as alias,
	(select name from TBL_AREA  where row_id=a.address2area) +', ' + (select city_name from TBL_CITY where row_id=(select area_belongs2city from TBL_AREA where row_id=a.address2area)) as 'address'
	from tbl_bus_cust a with(nolock) 
		inner join tbl_app_list_elm d with(nolock)  on  a.bc_type2app_elm = d.row_id  
		join TBL_ADDRESS b on b.row_id = a.bc2primary_addr  
	where 
	--1 = (CASE    
	--		when isnull(billing_station2branch,0)=1 then 1    
 --          when billing_station2branch = @sLoginBranchRowId then 1    
 --           else 0    
 --         end )   and
      
        (d.elm_ref = 'CORPORATE_CUSTOMER')    
      and  a.cust_name like @sUserSearchText       
                            
goto Normal_Exit;                      
                      
Custom_Error_Exit:                      
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
                      
Normal_Exit:                      
                      
end try                          
begin catch                           
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                      
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                      
end catch;       