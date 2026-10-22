 

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectCustomerBusinessUnit') and type = 'P')
begin
   drop procedure lgt_sp_SelectCustomerBusinessUnit;
end

go

CREATE procedure [dbo].[lgt_sp_SelectCustomerBusinessUnit] (    --  lgt_sp_SelectCustomerBusinessUnit 10,'','','',0,-1
@nTopRows int,                    
@sUserSearchText varchar(30),      
@sUmbrellaSearchText varchar(30),            
@sExcludeRowIds varchar(2000),
@sLoginBranchRowId int=0,
@nLocation int
)
as
begin try     
--select * from TBL_VEHICLE_MASTER                    
declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = ''; 
select top (@nTopRows) 
row_id as Code, 
business_unit as Text, * from tbl_business_unit 
where location2location=@nLocation and business_unit like @sUserSearchText    
order by business_unit       
goto Normal_Exit;                
Custom_Error_Exit:      
raiserror (@sCustomErrMsg, 0, 0) with nowait; 
Normal_Exit:       
end try                        
begin catch                   
select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();     
raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                 
end catch;