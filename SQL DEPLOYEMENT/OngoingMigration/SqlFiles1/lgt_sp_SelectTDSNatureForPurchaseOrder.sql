 -- exec lgt_sp_SelectTDSNatureForPurchaseOrder                 
 --@nTopRows =200,                  
 --@sUserSearchText='%%',                  
 --@sUmbrellaSearchText='%%', 
 --@sExcludeRowIds = ''
 -- --@sLoginBranchRowId=0

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectTDSNatureForPurchaseOrder') and type = 'P')
begin
   drop procedure lgt_sp_SelectTDSNatureForPurchaseOrder;
end
go


create procedure [dbo].[lgt_sp_SelectTDSNatureForPurchaseOrder]  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000)             
 -- @sLoginBranchRowId int              
)
             
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';              
       
select top (@nTopRows)
		tds.row_id as Code,
		tds.tds_nature as Text
	from 
		TBL_TDS_NATURE tds
	join 
		TBL_APP_LIST_ELM b ON tds.tds_nature2app_elm = b.row_id
	where 
		LTRIM(RTRIM(UPPER(b.elm_ref))) = 'ACTIVE'
		and tds.tds_nature like '%' + @sUserSearchText + '%'
		and (isnull(@sExcludeRowIds, '') = '' or charindex(',' + cast(tds.row_id as varchar) + ',', ',' + @sExcludeRowIds + ',') = 0)
	order by 
		tds.tds_nature;


goto Normal_Exit;   
                
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;          
                   
Normal_Exit:        
                
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;