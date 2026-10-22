if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_RevertCreditInvoiceEntity') and type = 'P')
begin
   drop procedure lgt_sp_RevertCreditInvoiceEntity;
end

go




  
CREATE proc [dbo].[lgt_sp_RevertCreditInvoiceEntity]       
(@ChHDID int,@LoginBranchID int)  
as  
begin  
  
Declare @f_obj_id int,@f_row_id int  
set @f_obj_id=1001;                                  
set @f_row_id =@ChHDID;    
Declare @Debit_RowID int,@Credit_RowID int,@AGAINSTREFERENCE int,@series_id varchar(150);     
 declare @vmaster_row_id  as [int] ,@reference_row_id int,@vch_doc_type2app_elm INT,@vmaster2vouchertype int   
declare @vdetails_row_id int, @siteid int   ;  
set @siteid =1       
--set @Debit_RowID=268435687; set @Credit_RowID=268435634;            
EXEC [Usp_Getapp_list_elm] 'CREDIT', 'BILL_RECEIPT_TYPES',@Credit_RowID output              
EXEC [Usp_Getapp_list_elm] 'DEBIT', 'VOUVHER_TYPE',@Debit_RowID output    
EXEC [Usp_Getapp_list_elm] 'AGAINSTREFERENCE', 'REFERNCE_TYPE' ,@AGAINSTREFERENCE output     
  
select @vmaster2vouchertype=row_id from TBL_VOUCHERTYPE  where vt_name ='Credit Note'  
  
if exists (SELECT TOP 1 row_id FROM TBL_VMASTER with(nolock) WHERE _f_row_id=@f_row_id AND _f_obj_id=@f_obj_id)  
BEGIN  
declare @oldVmasterId int,  
@vch_date datetime2,@vch_remarks varchar(max),@create_date datetime2,@doc_num varchar(100),@vmaster2branch int,@vmaster2busdept int,@vch_createdfor2bus_acc int,@vch_createdby2user int,  
@vch_belongs2fin_year int,@vch_status2app_elm int,@is_edit int, @APIEntry int  
SELECT TOP 1 @oldVmasterId=row_id,@vch_date=vch_date,@vch_remarks=vch_remarks,@create_date=create_date,@doc_num=doc_num,@vch_createdfor2bus_acc=vch_createdfor2bus_acc,  
@vch_doc_type2app_elm=vch_doc_type2app_elm,@vmaster2branch=vmaster2branch,@vmaster2busdept=vmaster2busdept,@vch_createdby2user=vch_createdby2user,  
@vch_belongs2fin_year=vch_belongs2fin_year,@vch_status2app_elm=vch_status2app_elm,@is_edit=is_edit,@APIEntry=APIEntry  
FROM TBL_VMASTER with(nolock) WHERE _f_row_id=@f_row_id AND _f_obj_id=@f_obj_id  
     DECLARE @getSeriesId VARCHAR(20);                      
  EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@getSeriesId output                      
  set @series_id=@getSeriesId      
  --SQL Script to generate VMaster Row Id                                  
 select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                                                                                 
     update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                           
     select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)    
  
   insert into TBL_VMASTER (row_id,vch_date,vch_remarks,create_date,doc_num,vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,series_id,  
   vch_doc_type2app_elm,  is_edit,_f_row_id,_f_obj_id,APIEntry)    
 values(@vmaster_row_id,@vch_date,@vch_remarks,@create_date,@doc_num,@vmaster2vouchertype,@vmaster2branch,@vmaster2busdept,@vch_createdfor2bus_acc,@vch_createdby2user,@vch_belongs2fin_year,@vch_status2app_elm,  
 @series_id,@vch_doc_type2app_elm,@is_edit,@f_row_id,@f_obj_id,@APIEntry)  
 --select @vmaster_row_id,vch_date,vch_remarks,create_date,doc_num,vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,@getSeriesId,  
 --@vch_doc_type2app_elm,is_edit,_f_row_id,_f_obj_id,APIEntry FROM TBL_VMASTER with(nolock) WHERE _f_row_id=@f_row_id AND _f_obj_id=@f_obj_id  
  
 if exists (SELECT TOP 1 row_id FROM TBL_VOUCHER_DETAIL with(nolock) WHERE voucherdetail2vmaster=@oldVmasterId)  
 begin  
   declare @nchrgCounts int = 0, @nchrgIndex int = 0                                  
                               
    declare @aChrgeRowIds table (                                      
    chrg_index int,                                  
    row_id int primary key,  
    amount float,voucherdetail2vmaster int  
    ,voucherdetail2ledgers int,vch_amt_type2app_elm int,narration varchar(500)          
    );        
      
    insert into @aChrgeRowIds (chrg_index,row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers ,vch_amt_type2app_elm ,narration)                                    
    select row_number() over(order by ccS.row_id asc) as row_num,ccS.row_id,ccS.amount,ccS.voucherdetail2vmaster,ccS.voucherdetail2ledgers ,ccS.vch_amt_type2app_elm ,ccS.narration                                    
  from TBL_VOUCHER_DETAIL  ccS with(nolock)                                  
                              
 where ccS.voucherdetail2vmaster=@oldVmasterId                                  
   set @nchrgCounts = @@rowcount;                                    
    set @nchrgIndex = 1;                                  
      while (@nchrgIndex <= @nchrgCounts)                                   
    begin   
    declare @row_id int ,@amount float,@voucherdetail2vmaster int,@voucherdetail2ledgers int ,@vch_amt_type2app_elm int ,@narration varchar(500)  
     select @row_id=row_id,@amount= amount,@voucherdetail2vmaster =voucherdetail2vmaster,@voucherdetail2ledgers =voucherdetail2ledgers ,  
  @vch_amt_type2app_elm =vch_amt_type2app_elm ,@narration=narration from  @aChrgeRowIds where chrg_index=@nchrgIndex  
  if @vch_amt_type2app_elm=@Debit_RowID  
  begin  
   select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                       
     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                                                                      
     select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)    
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)  
   values(@vdetails_row_id,@amount,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')  
  
  
  if exists(Select top 1 ref_vch_no2voucherdetail FROM [TBL_REFERENCE ] with(nolock) where  amt_type2app_elm=@Debit_RowID and ref_vch_no2voucherdetail=@row_id)  
  begin  
        select @reference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                                                                 
    update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                          
    select @reference_row_id = POWER(2,28)*@siteid + isnull(@reference_row_id,1)      
  
   insert into [TBL_REFERENCE ](row_id,referenceid,amount,ref_vch_no2voucherdetail,ref_branch2branch,ref_type2app_elm,amt_type2app_elm,referencedate)                                                            
    values (@reference_row_id,@doc_num,@amount,@vdetails_row_id,@vmaster2branch,@AGAINSTREFERENCE,@Debit_RowID,@vch_date)   
  end  
  
  
  
  
  end  
  else if @vch_amt_type2app_elm=@Credit_RowID  
  begin  
   select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                       
     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                                                                      
     select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)    
  
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)  
   values(@vdetails_row_id,@amount,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')  
  
    
  
 end  
  set @nchrgIndex=@nchrgIndex+1;   
    end  
  
 end  
  
    
END  
  
update LH set LH.lr_ops_status2app_elm=SD.last_lr_ops_status2app_elm         
 from TBL_CHALLEN_DETAILS_SALES SD        inner join  tbl_lr_head LH on LH.row_id=SD.chal_for2challr_head       
 where SD.chal_for2chal_head=@ChHDID   
  
declare @Revert int        
select @Revert=e.row_id  from tbl_app_list_elm e ,tbl_app_list a where e.list_elm2app_list =a.row_id  and a.list_ref = 'LR_BILLING_STATUS' and elm_ref = 'REVERT'        
update tbl_challen_head_Sales set chal_status = @Revert where row_id= @ChHDID        
end  
  