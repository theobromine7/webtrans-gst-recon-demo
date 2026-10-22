       
-- select lgt_fn_CalculateGSTLRWise( 1, 1, '813390287', 1 )  

alter function [dbo].[lgt_fn_CalculateGSTLRWise]                    
(@JWF_GST_STATE_COMPARE int,@JWF_BUS_ACC_STATE INT,@LRSstr varchar(max),@JWF_APPLY_GST int)         
RETURNS  @rtnTable TABLE         
(        
    -- columns returned by the function        
   lrID int,CGST float,SGST float,IGST float,UGST float        
)        
as                     
Begin          
        
Declare @LRGSTtbl table (lrID int,CGST float,SGST float,IGST float,UGST float)         
        
        
Declare @TO_PAY_row_id int, @TBB_row_id int,@PAID_row_id int              
select top 1 @TO_PAY_row_id=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='TO_PAY'              
select top 1 @TBB_row_id=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='TBB'              
select top 1 @PAID_row_id=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='PAID'              
              
Declare @CGST float,@SGST float,@IGST float,@UGST float                    
select top 1 @CGST=cgst_reg,@SGST=sgst_reg,@IGST=igst_reg,@UGST=ugst_reg from TBL_GST_TAX_DTLS with(nolock)                    
                 
                    
declare @ncount int,@nIndex int =1;                    
SELECT @ncount=count(value) FROM STRING_SPLIT(@LRSstr, ',');                    
declare @LRTable table (Id int primary key,SValue varchar(250))                    
insert into @LRTable                     
SELECT row_number() OVER (ORDER BY value) ,value  FROM STRING_SPLIT(@LRSstr, ',')                     
                    
if(@ncount > 0)                    
begin                    
Declare @strVar Varchar(250);                    
while (@ncount>=@nIndex)                    
begin                    
DECLARE @spltStr varchar(max);                    
DECLARE @CSAmount float, @LRID Int;                    
select @spltStr=SValue from @LRTable where Id=@nIndex                    
                  
  set @spltStr = Replace(@spltStr, '.', '@');                  
                   
set @spltStr = Replace(@spltStr, ':', '.');                   
             
SELECT @CSAmount = isnull(Try_convert(float,Replace(ParseName(@spltStr, 1),'@','.')),0)         
if(@JWF_APPLY_GST=0)        
begin        
set @CSAmount=0        
end        
SELECT @LRID=isnull(Try_convert(int,ParseName(@spltStr, 2)),0)                    
if(@LRID > 0)                    
begin                    
Declare @lr_payment_type2app_elm int ,@FromStateID int,@ToStateID int,@BillingPartyStateID int                    
                    
select @lr_payment_type2app_elm=a.lr_payment_type2app_elm,@FromStateID=FAD.address2state ,@ToStateID=TAD.address2state,@BillingPartyStateID=TbAD.address2state  
from TBL_LR_HEAD a                     
inner join TBL_BRANCH Fb on a.lr_frm2branch=fb.row_id                    
inner join TBL_ADDRESS FAD on Fb.br_primary_add2address=FAD.row_id                    
inner join TBL_BRANCH Tb on a.lr_to2branch=Tb.row_id                    
inner join TBL_ADDRESS TAD on Tb.br_primary_add2address=TAD.row_id                    
inner join TBL_BUS_CUST Tbs on a.lr_cor2bc_cust=Tbs.row_id                    
inner join TBL_ADDRESS TbAD on Tbs.bc_billing2address=TbAD.row_id                    
where a.row_id=@LRID                     
end                    
declare @LRIGST float,@LRCGST float,@LRSGST float,@IsSameGST bit=0;                    
                    
IF(@JWF_GST_STATE_COMPARE=1)                    
BEGIN                     
IF(@FromStateID=@ToStateID)                    
BEGIN                    
set @IsSameGST=1                    
END                    
END                    
else IF(@JWF_GST_STATE_COMPARE=2)                    
BEGIN                     
IF(@FromStateID=@BillingPartyStateID)                    
BEGIN                    
set @IsSameGST=1                    
END                    
                    
END                    
else IF(@JWF_GST_STATE_COMPARE=3)                    
BEGIN                     
IF(@JWF_BUS_ACC_STATE=@BillingPartyStateID)                    
BEGIN      
set @IsSameGST=1                    
END                    
END                    
else IF(@JWF_GST_STATE_COMPARE=4)                    
BEGIN                     
IF(@lr_payment_type2app_elm=@PAID_row_id)                    
BEGIN          
IF(@BillingPartyStateID=@FromStateID)                    
begin                    
set @IsSameGST=1                    
end            
END                    
else IF(@lr_payment_type2app_elm=@TO_PAY_row_id)                    
BEGIN                    
IF(@BillingPartyStateID=@ToStateID)                    
begin                    
set @IsSameGST=1                    
end                    
END                    
else IF(@lr_payment_type2app_elm=@TBB_row_id)                    
BEGIN                    
IF(@BillingPartyStateID=@FromStateID)                    
begin                    
set @IsSameGST=1                    
end                    
END                    
END                    
                    
if(@IsSameGST=1)                    
begin                    
set @LRCGST= (@CSAmount * @CGST) / 100                    
set @LRSGST= (@CSAmount * @SGST) / 100                    
insert into @LRGSTtbl (lrID,CGST,SGST,IGST,UGST)                    
values (@LRID,@LRCGST,@LRSGST,0,0)                    
end                    
else                    
begin                    
set @LRIGST= (@CSAmount * @IGST) / 100                    
                    
insert into @LRGSTtbl (lrID,CGST,SGST,IGST,UGST)                    
values (@LRID,0,0,@LRIGST,0)                    
End                    
                    
set @nIndex=@nIndex+1                    
end                    
end           
        
   insert into @rtnTable        
	SELECT lrID,CGST,SGST,IGST,UGST FROM @LRGSTtbl         
return               
End 