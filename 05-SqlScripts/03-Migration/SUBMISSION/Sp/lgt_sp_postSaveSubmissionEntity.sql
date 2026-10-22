if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveSubmissionEntity') and type = 'P')
begin
   drop procedure lgt_sp_postSaveSubmissionEntity;
end

go
      
  
                             
  
  
                             
CREATE proc [dbo].lgt_sp_postSaveSubmissionEntity                                                                 
(@SubHDID int,@LoginBranchID int,@isNew int,@sDeletedInvRowIds varchar(max),@sAddedInvRowIds varchar(max),@finYearID int)                                                       
                            
                      
                                      
as                                                                  
begin                                                                  
Declare @Debit_RowID int,@Credit_RowID int,@NEWREFERENCE int;                                                
--set @Debit_RowID=268435687; set @Credit_RowID=268435634;                                            
EXEC [Usp_Getapp_list_elm] 'CREDIT', 'BILL_RECEIPT_TYPES',@Credit_RowID output                                              
EXEC [Usp_Getapp_list_elm] 'DEBIT', 'VOUVHER_TYPE',@Debit_RowID output                                    
EXEC [Usp_Getapp_list_elm] 'NEWREFERENCE', 'REFERNCE_TYPE' ,@NEWREFERENCE output                                     
Declare                                                              
@vmaster2vouchertype int,@vch_doc_type2app_elm int,@f_obj_id int,@f_row_id int,@vch_status2app_elm int,                                                                  
@vch_remarks varchar(max), @siteid int,@IsFinal int                                                                  
set @siteid =1                                                        
declare @branches2ledgers int;                                                      
select top 1  @branches2ledgers=branches2ledgers from tbl_branch with (nolock) where row_id =@LoginBranchID                                                      
   select top 1 @IsFinal=isnull(isFinal,0) from TBL_BILL_SUBMISSION with(nolock) where row_id=@SubHDID                                                            
set @f_obj_id=172                                                                  
                                                                  
--set @vch_status2app_elm=268435547                                                  
EXEC [Usp_Getapp_list_elm] 'ACTIVE', 'OBJECT_STATUS',@vch_status2app_elm output                                               
                                             
                                                  
                                                 
                                                                
select @vch_doc_type2app_elm=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref = 'CREDITINVOICE'                                      
select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Sales'                                                                  
                                                                 
                                                                  
                                                                 
                                                    
if(@isNew=1)                                                                  
begin                                                                  
DECLARE @getSubNumber VARCHAR(150);                                                    
EXEC lgt_sp_GetSubmissionNumber  @LoginBranchID, @getSubNumber output                                                   
update TBL_BILL_SUBMISSION set submissionid=@getSubNumber where row_id=@SubHDID;                                                  
end                                                  
                                                 
                            
                         
                        
                                        
 if(@sAddedInvRowIds<>'')                                                                  
   begin                                                                  
    -- Inv flag update submit start                                                                               
update TBL_CHALLEN_HEAD_SALES set isSubmitted=1 where row_id in (                                                                    
select cast( isnull(item,0) as int) as item from dbo.SplitString(@sAddedInvRowIds,',')                     
 )                                                                  
    -- Inv flag update submit end                                                        
    end                                                          
                          
if(@sDeletedInvRowIds <> '')                                                        
 begin                         
  -- delete Inv flag update submit reverse start                                              
                                                  
update TBL_CHALLEN_HEAD_SALES set isSubmitted=0 where row_id in (                                                                    
select cast( isnull(item,0) as int) as item from dbo.SplitString(@sDeletedInvRowIds,',')                                                     
 )                                 
                                                        
 -- deleteInv flag update submit reverse End                                                        
 end                                                        
                                
                        
 if @IsFinal=1                                      
 begin                                      
 Declare @isPost int;                                
 set @isPost=0;                                
  select @isPost=isnull(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name ='creditbillsaleposting'                                
 print @isPost                        
 if @isPost=2                          
 begin                        
 --Posting Start ----                        
                     
  Declare @submissionid varchar(150);                      
  Declare @SubDate datetime2;                      
  declare @bill_sub2branch int;                    
                    
  select @submissionid=submissionid,@SubDate=date,@bill_sub2branch=bill_sub2branch from  TBL_BILL_SUBMISSION where row_id=@SubHDID;                       
  declare @tblchallenpost table (chal_index int primary key,CGST float,SGST float,IGST float,CSAMOUNT float,                                                  
 Discount float,Grand_Total float,CSNumber varchar(300),chal_for2bus_cust int                       
 )                                                  
 declare @nchalCounts int = 0, @nchalIndex int = 0                                                    
  insert into @tblchallenpost (chal_index ,CGST,SGST,IGST,CSAMOUNT,Discount,                                                  
  Grand_Total,CSNumber,chal_for2bus_cust )                                                  
 select ROW_NUMBER() over(order by CH.chal_for2bus_cust asc) ,                      
sum(isnull(CH.CGST,0)) as CGST,sum(isnull(CH.SGST,0)) as SGST,                                                   
 sum(isnull(CH.IGST,0)) as IGST, sum(isnull(CH.total_amount,0)) as CSAMOUNT                                                 
 ,sum(isnull(CH.Discount,0)) as Discount, sum(ISNULL(CH.grand_total,0)) as Grand_Total ,                       
 max(CH.challen_id) as CSNumber,                       
 CH.chal_for2bus_cust as chal_for2bus_cust                      
 from   TBL_CHALLEN_HEAD_SALES CH                        
 inner join TBL_BILL_SUBM_REMARKS SR on CH.row_id=SR.bill_sum_rem2challen                        
 where SR.bill_sum_rem2bill_submission=@SubHDID                        
 group by CH.chal_for2bus_cust                      
                        
  set @nchalCounts = @@rowcount;                                                                  
   set @nchalIndex = 1;                        
       while (@nchalIndex <= @nchalCounts)                                                    
   begin       
                           
   declare @challen_head int,@CGST float,@SGST float,@IGST float,@CSAMOUNT float,@Discount float,@Grand_Total float,@chal_for2bus_cust int                    
                       
            
  select top 1 @CGST=CGST,@SGST=SGST,@IGST=IGST,@CSAMOUNT=CSAMOUNT,                                                  
    @Discount=Discount, @Grand_Total=Grand_Total,@chal_for2bus_cust= chal_for2bus_cust                       
                      
    from  @tblchallenpost where chal_index=@nchalIndex                           
         print @Grand_Total                
DECLARE @Crno VARCHAR(MAX)                                               
                                  
               select @Crno=COALESCE(@Crno + ', ', '') + CH.challen_id from                       
 TBL_CHALLEN_HEAD_SALES  CH inner join TBL_BILL_SUBM_REMARKS BSR                      
 on CH.row_id=BSR.bill_sum_rem2challen                       
 where BSR.bill_sum_rem2bill_submission=@SubHDID                      
                       
and CH.chal_for2bus_cust=@chal_for2bus_cust                      
                      
                      
                                               
     Declare @PartyName varchar(300);                             
  select top 1 @PartyName=cust_name from TBL_BUS_CUST where row_id=@chal_for2bus_cust                                  
  set @vch_remarks= 'Sub Number: ' +@submissionid+' ; PartyName : '+cast(@PartyName as varchar(20))+' ; Cr Number : '+@Crno;                            
                          
   declare @series_id varchar(150)                                                  
   DECLARE @getSeriesId VARCHAR(20);                                                  
  EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@getSeriesId output                                                  
  set @series_id=@getSeriesId                          
                        
  declare @vmaster_row_id  as [int] ,@reference_row_id int                                       
  --SQL Script to generate VMaster Row Id                                                                
 select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                                                                                                update tbl_rowids  set offset = offset +1  where tbl_id = 133              
 
    
      
         
         
            
               
                                                                     
     select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)                                                                
                                                                    
  insert into TBL_VMASTER (row_id,vch_date,vch_remarks,create_date,doc_num,vmaster2vouchertype,vmaster2branch,vch_belongs2fin_year,vch_status2app_elm,series_id,vch_doc_type2app_elm                                     
                                     
 ,  is_edit,_f_row_id,_f_obj_id,APIEntry)                                                                
   values (@vmaster_row_id,@SubDate,@vch_remarks,GETDATE(),@submissionid,@vmaster2vouchertype,                                            
    @bill_sub2branch,                        
 @finYearID,@vch_status2app_elm,@series_id,@vch_doc_type2app_elm,1,                                            
    @SubHDID,@f_obj_id,0)                            
                        
                    
                        
  -- debit part start                                                                
 --------------------------------------------------------                                                                
 -----SQL Script to generate voucher datsil row_id                                                                
   declare @vdetails_row_id    as [int]                                                                                                                                                 
   select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                  
     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                             
     select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                                
  declare @voucherdetail2ledgers int                                  
                                                                
    select top 1 @voucherdetail2ledgers=bus_cust_ledger2ledgers from TBL_BUS_CUST where row_id=@chal_for2bus_cust                                              
  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                                
  values (@vdetails_row_id,@Grand_Total,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')            
                      
                    
                  
                                   
  --select @reference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                   
  --  update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                                      
  --  select @reference_row_id = POWER(2,28)*@siteid + isnull(@reference_row_id,1)                                    
                                  
  --insert into [TBL_REFERENCE ](row_id,referenceid,amount,ref_vch_no2voucherdetail,ref_branch2branch,ref_type2app_elm,amt_type2app_elm,referencedate)                                                                                        
  --  values (@reference_row_id,@CSNumber,@Grand_Total,@vdetails_row_id,@chal_createdby2branch,@NEWREFERENCE,@Debit_RowID,@csDate)                         
                                                              
-- TBL_REFERENCE new logic Start                    
                    
declare @tblchallenRefpost table (chal_index int primary key,CSCHALLENID varchar(250),CSTOTAL float,RefCSDATE Datetime2                      
 )                                                  
 declare @nchalRefCounts int = 0, @nchalRefIndex int = 0,@nchalRefCounts1 int = 0;                    
                     
   insert into @tblchallenRefpost (chal_index ,CSCHALLENID,CSTOTAL,RefCSDATE)                     
select ROW_NUMBER() over(order by Ch.row_id asc),Ch.challen_id as CSCHALLENID, isnull(Ch.grand_Total,0) as CSTOTAL,ch.create_dt as RefCSDATE from                       
 TBL_CHALLEN_HEAD_SALES  Ch inner join TBL_BILL_SUBM_REMARKS BSR                      
 on Ch.row_id=BSR.bill_sum_rem2challen                       
 where BSR.bill_sum_rem2bill_submission=@SubHDID                      
 and Ch.chal_for2bus_cust=@chal_for2bus_cust         
               
 set @nchalRefCounts = @@rowcount;         
        
   set @nchalRefIndex = 1;                 
      PRINT 'cnt'         
  PRINT @nchalRefCounts             
         
  print 'reference_row_id'      
  PRINT @reference_row_id          
 declare @crefcnt int;                
 set @crefcnt=@nchalRefCounts-1;                
   while (@nchalRefIndex <= @nchalRefCounts)                                                   
   begin                      
    declare @Refchallen_head varchar(250),                                                  
  @RefGrand_Total float,@RefCSDATE datetime2                       
   --declare @refrowId int;                
   --set @refrowId=@reference_row_id-@crefcnt;          
       
    select @reference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                                                                                      
 
   
     
        
          
    update tbl_rowids  set offset = offset + 1  where tbl_id = 136                                                                                               
    select @reference_row_id = POWER(2,28)*@siteid + isnull(@reference_row_id,1)          
          
  select top 1 @Refchallen_head=CSCHALLENID,@RefGrand_Total=CSTOTAL,@RefCSDATE=RefCSDATE                      
                      
    from  @tblchallenRefpost where chal_index=@nchalRefIndex                       
    print 'generate VMaster1'      
 print '@nchalRefIndex'      
    PRINT @nchalRefIndex       
 print 'refrowid'      
 print @reference_row_id      
       
                                
  insert into [TBL_REFERENCE ](row_id,referenceid,amount,ref_vch_no2voucherdetail,ref_branch2branch,ref_type2app_elm,amt_type2app_elm,referencedate)                                                                                        
    values (@reference_row_id,@Refchallen_head,@RefGrand_Total,@vdetails_row_id,@bill_sub2branch,@NEWREFERENCE,@Debit_RowID,@RefCSDATE)           
 print 'insert done'        
    set @nchalRefIndex=@nchalRefIndex+1;                
 set @crefcnt=@crefcnt-1                
   end          
                    
          
  DELETE FROM @tblchallenRefpost           
-- TBL_REFERENCE new logic End                    
                    
                    
    if(@Discount <> 0)                                                                
  begin                                                                
                                                          
   select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                                                     
     update tbl_rowids  set offset = offset +1  where tbl_id = 134                           
     select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                           
                                                                
  select top 1 @voucherdetail2ledgers=ISNULL(chrg_expenses2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@DSC'                                                                
                                                    
                                                                
  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                               
  values (@vdetails_row_id,@Discount,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                                       
                                   
                         
  end                                                                
                                                                
                                                             
  -- debit part end                          
  --@CGST float,@SGST float,@IGST                 
  --credit part start                                                                
  if @CGST <> 0                                                                
  begin                                                                
    select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                    
     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                                                                                                    
   select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                     
                                                                
  select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'                                                                
                                                 
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                                
  values (@vdetails_row_id,@CGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                                                
  end                                                                
                                                                
    if @SGST <> 0                                                                
  begin                                                                
    select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                                
     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                       
     select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                                
                                                                
  select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'                                                                
                                                                
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                                
  values (@vdetails_row_id,@SGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                                                
  end                                             
                                                                
   if @IGST <> 0                                                                
  begin                                                                
    select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                    
     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                                                                                    
     select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                                
                                                                
  select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'                                                                
                                       
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                                
  values (@vdetails_row_id,@IGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                                                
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
 inner join TBL_BILL_SUBM_REMARKS BSR on BSR.bill_sum_rem2challen=ccs.chal_for2chal_head                      
 inner join TBL_CHALLEN_HEAD_SALES CHS on CHS.row_id=ccS.chal_for2chal_head         
 where BSR.bill_sum_rem2bill_submission =@SubHDID                      
 and CHS.chal_for2bus_cust=@chal_for2bus_cust                      
  group by crgh.chrg_income2ledger                       
                                                               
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
    delete from   @aChrgeRowIds                                                          
  --charge insert end                                                                
                                                                
  --credit part end                          
                        
                        
               
                        
                        
    set @nchalIndex=@nchalIndex+1;                        
   end                        
                         
                        
 --Posting End -----                        
                        
 end                        
 end                        
                        
                        
--end                                                                  
end                                                                  
---end proc  