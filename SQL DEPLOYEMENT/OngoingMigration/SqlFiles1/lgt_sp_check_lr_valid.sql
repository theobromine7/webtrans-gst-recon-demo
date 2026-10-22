if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_check_lr_valid') and type = 'P')
begin
   drop procedure lgt_sp_check_lr_valid;
end

go

          
      
CREATE proc lgt_sp_check_lr_valid      
(@lrID varchar(100),      
@invoiceNo varchar (100)      
)      
as      
begin      
  Declare  @isExist int;    
set @isExist=0;      
if(@lrID <> '')      
begin      
if exists (select top 1 row_id from TBL_LR_HEAD with(nolock) where lr_id=@lrID)      
begin      
set @isExist=1;    
select top 1 row_id as LD_rowId,lr_id as lr_id,@invoiceNo as invoice_no, @isExist as isExists from TBL_LR_HEAD with(nolock) where lr_id=@lrID     
end      
end      
else if(@invoiceNo <> '')      
begin      
if exists (select top 1 row_id from TBL_LR_DETAILS with(nolock) where invoice_no=@invoiceNo)      
begin      
set @isExist=1;    
select top 1 0 as LD_rowId,'' as lr_id,@invoiceNo as invoice_no, @isExist as isExists     
    
end     
    
end      
      
  if @isExist=0    
begin    
select 0 as LD_rowId,@lrID as lr_id,@invoiceNo as invoice_no,@isExist as isExists    
end    
end      
   
      


