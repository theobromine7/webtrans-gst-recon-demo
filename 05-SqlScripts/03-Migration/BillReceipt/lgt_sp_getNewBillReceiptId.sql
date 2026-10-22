  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getNewBillReceiptId' and type = 'P')
begin
   drop procedure lgt_sp_getNewBillReceiptId;
end

go

create procedure lgt_sp_getNewBillReceiptId(  
 @nLoginBranchRowId int,  
 @sFinancialYear varchar(4),  
 @sNewGdmId varchar(15) output  
)   
as  
begin  
 declare @nCounterPadSize int = (select cast(def_value as int) from tbl_app_config_var where var_name = 'LGT_BILL_RECEIPT_NUM_SCHEME_PADSIZE');  
 declare @sPadZeros varchar(10) = replicate('0',@nCounterPadSize), @nGdmNewCounter int = 0, @sGdmNewCounter varchar(15) = '', @sBranchId varchar(6) = '';  
   
 select @nGdmNewCounter = gdm_counter,   
  @sBranchId = (select branch_id from tbl_branch where row_id = @nLoginBranchRowId)  
 from s_gdm_num_scheme with (updlock, index(unique_gdm_num_scheme))  
 where branch_row_id = @nLoginBranchRowId;  
  
 update s_gdm_num_scheme   
 set gdm_counter = gdm_counter + 1   
 where branch_row_id = @nLoginBranchRowId;  
  
 set @sGdmNewCounter = format(@nGdmNewCounter, @sPadZeros);    
 set @sNewGdmId = concat(@sFinancialYear, @sBranchId, @sGdmNewCounter);   
end;  
  