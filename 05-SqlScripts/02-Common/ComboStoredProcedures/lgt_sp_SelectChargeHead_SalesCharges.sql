  
 if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectChargeHead_SalesCharges') and type = 'P')
begin
 drop procedure lgt_sp_SelectChargeHead_SalesCharges;
end
go
 -- lgt_sp_SelectChargeHead_SalesCharges 500,'%','%%','','268435466,268435467'
CREATE procedure lgt_sp_SelectChargeHead_SalesCharges    
(                    
 @nTopRows int,                    
 @sUserSearchText varchar(30),                    
 @sUmbrellaSearchText varchar(30),                    
 @sExcludeRowIds varchar(2000) ,
 @ExcludeCode VARCHAR(max) = '' --added for exclude combo row_id

 -- @sLoginBranchRowId int                 
)                    
as                        
begin try                        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                    
      declare @customer_type2app_elm int;    
 select top (@nTopRows) 
           ch.row_id as Code, 
           ch.title  as Text
    from   TBL_CHRG_TMPL_DEF def
           inner join TBL_CHRG_TMPL_DET det On det.chrg_tmpl_det2chrg_tmpl_def = def.row_id
           inner join TBL_CHRG_HEAD ch On ch.row_id = det.chrg_tmpl_det2chrg_head
    Where  def.tml_id = 'LR' 
AND (
       ISNULL(@ExcludeCode, '') = '' 
       OR ch.row_id NOT IN (
            SELECT TRY_CAST(items AS INT) 
            FROM dbo.Split_01(@ExcludeCode, ',') 
            WHERE ISNUMERIC(items) = 1
       )
	   );
goto Normal_Exit;                    
                    
Custom_Error_Exit:                    
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                    
                    
Normal_Exit:                    
                    
end try                        
begin catch                         
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                    
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                    
end catch;