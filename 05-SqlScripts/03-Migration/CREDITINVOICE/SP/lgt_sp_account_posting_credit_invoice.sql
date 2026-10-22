         
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_account_posting_credit_invoice') and type = 'P')
begin
   drop procedure lgt_sp_account_posting_credit_invoice;
end

go
         
          
CREATE proc [dbo].[lgt_sp_account_posting_credit_invoice]                                         
(@ChHDID int,@LoginBranchID int,@LoginAccountID int,@LoginUserID int,
@LoginDeptID int,@isNew int,
@finYearID int)                             
              
AS                                          
BEGIN 
 Declare @Debit_RowID int,@Credit_RowID int,@NEWREFERENCE int;                        
EXEC [Usp_Getapp_list_elm] 'CREDIT', 'BILL_RECEIPT_TYPES',@Credit_RowID output                      
EXEC [Usp_Getapp_list_elm] 'DEBIT', 'VOUVHER_TYPE',@Debit_RowID output            
EXEC [Usp_Getapp_list_elm] 'NEWREFERENCE', 'REFERNCE_TYPE' ,@NEWREFERENCE output

Declare @CSAmount float ,@CSNumber varchar(50), @chal_for2bus_cust int,   @PartyName varchar(200),                                     
@vmaster2vouchertype int,@vch_doc_type2app_elm int,@f_obj_id int,@f_row_id int,@vch_status2app_elm int,                                          
@vch_remarks varchar(max),@csDate datetime2,@series_id varchar(150),@Total_Received_Amount float,@CSDiscount float,                                          
@CSCGST float,@CSSGST float,@CSIGST float, @siteid int,@IsFinal int , @nTransportMode int ;    

set @siteid =1

declare @branches2ledgers int;                              
select top 1  @branches2ledgers=branches2ledgers from tbl_branch with (nolock) where row_id =@LoginBranchID                              
                                       
set @f_obj_id=1001 ;                                        
set @f_row_id =@ChHDID ;                                         
                         
EXEC [Usp_Getapp_list_elm] 'ACTIVE', 'OBJECT_STATUS',@vch_status2app_elm output                       
                                  
                                        
select @vch_doc_type2app_elm=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref = 'CREDITINVOICE'              
select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Sales' 

select @CSCGST=ISNULL(CGST,0),@CSSGST=ISNULL(SGST,0),@CSIGST=ISNULL(IGST,0),@CSDiscount=ISNULL(Discount,0),@Total_Received_Amount=grand_Total,                      
		@csDate=create_dt, @CSAmount=ISNULL(total_amount,0),@CSNumber=ISNULL(challen_id,''),                      
		@IsFinal=isnull(isFinal,0),@chal_for2bus_cust=chal_for2bus_cust , @nTransportMode=transport_mode2app_elm
from TBL_CHALLEN_HEAD_SALES with(nolock) where row_id=@ChHDID             
 
 --- Update GST Percent to Challen Head -----------------------------------
Declare @CGST float,@SGST float,@IGST float,@UGST float              
select top 1 @CGST=cgst_reg,@SGST=sgst_reg,@IGST=igst_reg,@UGST=ugst_reg from TBL_GST_TAX_DTLS with(nolock)  where gst_mode=@nTransportMode
select top 1 @PartyName=cust_name from TBL_BUS_CUST where row_id=@chal_for2bus_cust           

 if @IsFinal=1                
 begin      
 UPDATE lc
SET lc.lr_chrg_challan2challen = @ChHDID
FROM tbl_lr_head lh
INNER JOIN TBL_CHALLEN_CHARGES_SALES cs 
    ON cs.chal_for2challr_head = lh.row_id
INNER JOIN TBL_LR_CHARGES lc  
    ON lc.lr_chrg_item2lr_head = lh.row_id
WHERE lc.lr_chrg_hd2chrg_hd = cs.chal_charges2charg_head
  AND ISNULL(cs.is_allow,0) = 1
  AND cs.chal_for2chal_head = @ChHDID;
  UPDATE lh
SET lh.is_used_after_closed = 1
FROM tbl_lr_head lh
WHERE EXISTS (
    SELECT 1
    FROM TBL_CHALLEN_CHARGES_SALES cs
    INNER JOIN TBL_LR_CHARGES lc  
        ON lc.lr_chrg_item2lr_head = lh.row_id
    WHERE lc.lr_chrg_hd2chrg_hd = cs.chal_charges2charg_head
      AND ISNULL(cs.is_allow,0) = 1
      AND cs.chal_for2chal_head = @ChHDID
      AND cs.chal_for2challr_head = lh.row_id
);     


UPDATE lh
SET lh.is_used_after_closed = 1
FROM tbl_lr_head lh
left join TBL_CHALLEN_DETAILS_SALES cds on cds.chal_for2challr_head=lh.row_id where 
cds.chal_for2chal_head=@ChHDID



delete from  TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head=@ChHDID and is_allow=0;

UPDATE cs
SET cs.chal_for2challr_charges = lc.row_id
FROM TBL_CHALLEN_CHARGES_SALES cs
INNER JOIN TBL_LR_CHARGES lc
    ON cs.chal_charges2charg_head = lc.lr_chrg_hd2chrg_hd
   AND cs.chal_for2chal_head = lc.lr_chrg_challan2challen
   AND ISNULL(cs.charges_amount,0) = ISNULL(lc.amount,0)
WHERE ISNULL(cs.is_allow,0) = 1
  AND cs.chal_for2chal_head = @ChHDID;

	Declare @isPost int;          
	set @isPost=0;          
	select @isPost=isnull(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name ='creditbillsaleposting'          
 if @isPost=1          
 begin          
      
 -- if super user edit after post done start----------------      
   if exists (Select top 1 row_id from TBL_VMASTER with(nolock) where _f_row_id=@ChHDID and _f_obj_id=1001)      
   begin      
   declare @VmRowID int;      
   Select top 1 @VmRowID=row_id from TBL_VMASTER with(nolock) where _f_row_id=@ChHDID and _f_obj_id=1001      
    if exists (Select top 1 row_id FROM [TBL_REFERENCE ] with(nolock) where referenceid =@CSNumber)      
   begin     
   --referenceid =@CSNumber
    delete FROM [TBL_REFERENCE ]  where  ref_vch_no2voucherdetail in
	(select row_id  from TBL_VOUCHER_DETAIL WHERE voucherdetail2vmaster=@VmRowID )   
   end 
   if exists(select top 1 row_id from TBL_VOUCHER_DETAIL with(nolock) WHERE voucherdetail2vmaster=@VmRowID)      
   begin      
   delete from TBL_VOUCHER_DETAIL WHERE voucherdetail2vmaster=@VmRowID      
       
   end      
   delete from TBL_VMASTER  WHERE row_id=@VmRowID      
   end      
  -- if super user edit after post done end----------------         
  DECLARE @GCno VARCHAR(MAX)                         
   set @GCno='';                        
  select  @GCno=COALESCE(@GCno + ', ', '') + LH.lr_id from TBL_CHALLEN_DETAILS_SALES CDS with(nolock)           
  inner join TBL_LR_HEAD LH with(nolock) on LH.row_id=CDS.chal_for2challr_head                                    
  where CDS.chal_for2chal_head=@ChHDID                            
                                    
  set @vch_remarks= 'CR Number: ' +@CSNumber+' ; PartyName : '+cast(@PartyName as varchar(20));                
                
            Declare @tblseries_id table(InvoiceNumber varchar(50) )                      
   delete from @tblseries_id                    
   insert into @tblseries_id(InvoiceNumber) exec lgt_sp_GetCashSeriesNumber @LoginBranchID                         
   select @series_id=InvoiceNumber FROM @tblseries_id                       
         
  declare @vmaster_row_id  as [int] ,@reference_row_id int                 
  --SQL Script to generate VMaster Row Id                                          
 select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                                                                                         
     update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                                   
     select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)                                          
                                              
  insert into TBL_VMASTER (row_id,vch_date,vch_remarks,create_date,doc_num,vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,series_id,vch_doc_type2app_elm               
               
 ,  is_edit,_f_row_id,_f_obj_id,APIEntry)                                          
   values (@vmaster_row_id,@csDate,@vch_remarks,GETDATE(),@CSNumber,@vmaster2vouchertype,                      
    @LoginBranchID,@LoginDeptID,@LoginAccountID,@LoginUserID,@finYearID,@vch_status2app_elm,@series_id,@vch_doc_type2app_elm,0,                      
    @f_row_id,@f_obj_id,0)                                          
                                       
                                        
                
          
              
                                          
    -- debit part start                                          
 --------------------------------------------------------                                          
 -----SQL Script to generate voucher datsil row_id                                          
   declare @vdetails_row_id    as [int]                                                                                                                           
   select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                
     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                       
     select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                          
  declare @voucherdetail2ledgers int            
                                          
    select top 1 @voucherdetail2ledgers=bus_cust_ledger2ledgers from TBL_BUS_CUST where row_id=@chal_for2bus_cust 
	if(@voucherdetail2ledgers is null or @voucherdetail2ledgers <0)
	begin
	 THROW 50001,
    'Debitor Ledger Not Available.',
    1;
	end
	if NOT EXISTS
       (
           SELECT 1
           FROM TBL_LEDGERS
           WHERE row_id = @voucherdetail2ledgers
       )
	   begin
	   THROW 50001,  
    'Debitor Ledger Not Available in Ledger master',  
    1; 
	   end
  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                          
  values (@vdetails_row_id,@Total_Received_Amount,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                  
             
  select @reference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                                                                       
    update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                
    select @reference_row_id = POWER(2,28)*@siteid + isnull(@reference_row_id,1)              
            
  insert into [TBL_REFERENCE ](row_id,referenceid,amount,ref_vch_no2voucherdetail,ref_branch2branch,ref_type2app_elm,amt_type2app_elm,referencedate,party2Buscust,Ref_FromDocument)                                                                  
    values (@reference_row_id,@CSNumber,@Total_Received_Amount,@vdetails_row_id,@LoginBranchID,@NEWREFERENCE,@Debit_RowID,@csDate,@chal_for2bus_cust,'CR')              
                                             
    if(@CSDiscount <> 0)                                          
  begin                                          
                                    
   select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                               
     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                                                                              
     select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                     
                                          
  select top 1 @voucherdetail2ledgers=ISNULL(chrg_expenses2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@DSC'                                          
                              
                                          
  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                          
  values (@vdetails_row_id,@CSDiscount,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                 
             
  --  select @reference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                                                                       
  --  update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                           
  --  select @reference_row_id = POWER(2,28)*@siteid + isnull(@reference_row_id,1)              
            
  --insert into [TBL_REFERENCE ](row_id,referenceid,amount,ref_vch_no2voucherdetail,ref_branch2branch,ref_type2app_elm,amt_type2app_elm,referencedate)                                                                  
  --  values (@reference_row_id,@CSNumber,@CSDiscount,@vdetails_row_id,@LoginBranchID,@NEWREFERENCE,@Debit_RowID,@csDate)              
      
  end                                          
                                          
                                       
  -- debit part end                                          
                                   
  --credit part start                                          
  if @CSCGST <> 0                                          
  begin                                          
    select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                              
     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                                                                              
   select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                               
                                          
  select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'                                          
                                          
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                          
  values (@vdetails_row_id,@CSCGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                          
  end                                          
                                          
    if @CSSGST <> 0                                          
  begin                                          
    select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                               
     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                 
     select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                          
                                          
  select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'                                          
                                          
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                          
  values (@vdetails_row_id,@CSSGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                          
  end                                          
                                          
   if @CSIGST <> 0                                          
  begin                                          
    select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                              
     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                                                              
     select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                          
                                          
  select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'                                          
                                          
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                          
  values (@vdetails_row_id,@CSIGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                          
  end                                          
                                          
  --charge insert start                                          
                                          
  declare @nchrgCounts int = 0, @nchrgIndex int = 0                                          
                                          
    declare @aChrgeRowIds table (                                  
    chrg_index int,                                          
    chrg_row_id int primary key,                                              
    chrg_amt float                                           
    );                                           
                                          
  insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                            
    select row_number() over(order by crgh.chrg_income2ledger asc) as row_num, crgh.chrg_income2ledger ,sum(charges_amount)                                            
  from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock)                                          
 inner join TBL_CHRG_HEAD crgh with(nolock) on ccS.chal_charges2charg_head=crgh.row_id                           
 where ccS.chal_for2chal_head=@ChHDID group by crgh.chrg_income2ledger                                           
   set @nchrgCounts = @@rowcount;                                            
    set @nchrgIndex = 1;                                          
    while (@nchrgIndex <= @nchrgCounts)                                           
    begin                                            
    Declare @chrgAmtvd float;                                          
    select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                        
     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                                                                              
     select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                          
                                          
  select top 1 @voucherdetail2ledgers=ISNULL(chrg_row_id,0),@chrgAmtvd=ISNULL(chrg_amt,0) from @aChrgeRowIds where chrg_index=@nchrgIndex                                          
   if(@chrgAmtvd > 0)                                  
   begin                                  
    insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                          
   values (@vdetails_row_id,@chrgAmtvd,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                          
   set @nchrgIndex=@nchrgIndex+1;                                   
   end                                  
    end                                       
                                          
  --charge insert end                                          
                                          
  --credit part end                  
                
  end          
 end  
 END
   
  