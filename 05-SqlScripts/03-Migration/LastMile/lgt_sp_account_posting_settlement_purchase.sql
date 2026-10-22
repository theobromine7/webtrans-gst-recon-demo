  if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_account_posting_settlement_purchase') and type = 'P')
	drop procedure lgt_sp_account_posting_settlement_purchase;

go	      

  CREATE Procedure [dbo].[lgt_sp_account_posting_settlement_purchase]  -- 846435099,1,268436477,'2024',''         
  (        
 --declare  
 @settHead int    ,                          
 @isNew bit,                             
 @LoginBranchID int  ,                            
 @finYearID varchar(4)=null,--='2024' ,                             
 @sJsonEntity varchar(max)  ,
 @LoginGodownId int=null   )                      
   as                  
begin                
          
  DECLARE @HAMALIAMT AS FLOAT=0, @DDRAMOUNT AS FLOAT=0        
          
 SELECT @HAMALIAMT =SUM( ISNULL( hamali_amount,0)) ,@DDRAMOUNT = SUM(ISNULL( ddr_amount,0))         
 FROM TBL_settlement_detail C WITH (NOLOCK) --  ISNULL( hamali_amount,0) + ISNULL( ddr_amount,0)<>0        
 WHERE set_for2st_head =@settHead           
           
         --select @HAMALIAMT,@DDRAMOUNT,(@HAMALIAMT + @DDRAMOUNT)  
          
  declare @sCustomErrMsg varchar(500) = '',@doc_typerowid  as int,@vmaster2vouchertype as  int  ,@_f_obj_id int =273        
   set @doc_typerowid =( select row_id from TBL_DOCUMENT_TYPES with (nolock)  where doc_type ='set')        
  set @vmaster2vouchertype =(select row_id from TBL_VOUCHERTYPE with (nolock)  where vt_name='Payment')        
           
          
 declare @vchrowid int               
 select @vchrowid = (select top 1 row_id from tbl_vmaster with (nolock) where               
 _f_obj_id = @_f_obj_id and _f_row_id =@settHead and vch_doc_type2app_elm = @doc_typerowid              
  and vmaster2vouchertype= @vmaster2vouchertype )           
          
  --select @vchrowid  
 if   exists(select   row_id from  tbl_vmaster  with(nolock)  where row_id =@vchrowid)                                   
   begin         
     --select 'delete'      
     delete from TBL_VOUCHER_DETAIL where                
    exists (select row_id from tbl_vmaster v   with(nolock)  where  _f_obj_id = @_f_obj_id and  _f_row_id =@settHead               
    and vch_doc_type2app_elm = @doc_typerowid and vmaster2vouchertype= @vmaster2vouchertype                
    and voucherdetail2vmaster =v.row_id and v.row_id >0)              
              
    delete   from tbl_vmaster where  _f_obj_id = @_f_obj_id and _f_row_id =@settHead               
  and vch_doc_type2app_elm = @doc_typerowid and vmaster2vouchertype= @vmaster2vouchertype               
  and  row_id >0             
              
  end              
         
     
 IF  (@HAMALIAMT + @DDRAMOUNT) <> 0         
       
 BEGIN         
          
 VoucherPosting:             
 DECLARE @TGCno VARCHAR(MAX)                          
    set @TGCno='';                        
    select  @TGCno=COALESCE(@TGCno + ', ', '') + LH.lr_id from TBL_settlement_detail CDS with(nolock)                                    
    inner join TBL_LR_HEAD LH with(nolock) on LH.row_id=CDS.lr2lr_head                                    
    where  CDS.set_for2st_head=@settHead    and ( ISNULL( hamali_amount,0)  <>0        
 or ISNULL( ddr_amount,0)<>0)        
        
    
              
  DECLARE @series_id VARCHAR(20);                            
  --EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@series_id output                 
   declare @nGenerateSeries int = 1 
	 while (@nGenerateSeries > 0) -- this blok is to avoid duplicate series number error
		begin
			EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@series_id output
			select @nGenerateSeries = count(1) from tbl_vmaster where series_id =@series_id
		end          
 declare  @vmaster_row_id  as [int]                  
 --SQL Script to generate VMaster Row Id                                          
             
 --SELECT @vmaster_row_id= offset FROM tbl_vm_rowid with (updlock) WHERE tbl_id=133                                                  
 --   update tbl_vm_rowid --with(rowlock)                     
 --   set offset=offset+1 where tbl_id=133                                                  
 --   Select @vmaster_row_id=cast(POWER(2,29)*3+@vmaster_row_id          as int)               
      exec  lgt_sp_CreateRowID 1, 133,@vmaster_row_id output                                      
           
   DECLARE     @tdate datetime,  @BookingAmount float=0, @debitLedgerrowid int, @vch_remarks   varchar(200)  ,        
   @LoginDeptID as int ,@LoginUserID int,@LoginAccountID int,@settlementno as varchar(20)         
           
   declare @creditLedgerrowid as int =0, @cramt as float         
         
 declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');          
 declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');           
 declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');           
        
 select @tdate = create_dt,@LoginBranchID = set_createdby2branch ,@LoginAccountID = set_createdfor2bus_acc              
   , @LoginDeptID =set_createdfor2bus_dept,@LoginUserID = set_createdby2user ,@settlementno = settlement_no         
 from TBL_Settlement_Head  where row_id = @settHead           
        
 set @vch_remarks = ' Settlement no ' + @settlementno + ' Lrno : ' +@TGCno        
        
insert into TBL_VMASTER (row_id,vch_date,vch_remarks, create_date ,doc_num,              
   vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,              
   vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,series_id,vch_doc_type2app_elm ,          
   is_edit,_f_row_id,_f_obj_id,APIEntry)           
           
     values         
         
 (@vmaster_row_id,@tdate,@vch_remarks, GETDATE() ,@settlementno,@vmaster2vouchertype,                      
    @LoginBranchID,@LoginDeptID,@LoginAccountID,@LoginUserID,0,              
    @vch_status2app_elm,@series_id,@doc_typerowid,0,                      
    @settHead,@_f_obj_id,0)                      
          
 --select @series_id         
        
    declare @vdetails_row_id    as [int]                                                                                                                           
            
          
 IF @HAMALIAMT > 0         
 BEGIN        
           
  --set @vdetails_row_id =0                                                                                                                   
  --     select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                         
  --     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                       
  --     select @vdetails_row_id = POWER(2,28)*1 + isnull(@vdetails_row_id,1)          
          
  exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output          
        
  DECLARE @HamaliLedgerrowid as int         
  set @HamaliLedgerrowid =(select chrg_expenses2ledger from tbl_chrg_head with(nolock)  where chrg_code ='@HAM')        
  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)                                          
  values (@vdetails_row_id,@HAMALIAMT,@vmaster_row_id, @HamaliLedgerrowid,@Debit_RowID,'Debit')                                          
           
  END                                      
  IF @DDRAMOUNT > 0         
 BEGIN        
 set @vdetails_row_id =0        
  --select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                         
  --     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                       
  --     select @vdetails_row_id = POWER(2,28)*1 + isnull(@vdetails_row_id,1)          
       exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output        
        
  DECLARE @ddrLedgerrowid as int         
  set @ddrLedgerrowid =(select chrg_expenses2ledger from tbl_chrg_head  with(nolock) where chrg_code ='@DDR')        
  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)                                          
  values (@vdetails_row_id,@DDRAMOUNT,@vmaster_row_id, @ddrLedgerrowid,@Debit_RowID,'Debit')                                          
           
  END                                      
        
                 
   --select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                          
   --update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                       
   --select @vdetails_row_id = POWER(2,28)*1 + isnull(@vdetails_row_id,1)              
   exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output        
        
   --set @creditLedgerrowid =              
 --  isnull((select  branches2ledgers from tbl_branch with (nolock) where row_id = @LoginBranchID ) ,0)   
 
   DECLARE @GodownWiseCashLedger INT = 0  
  
SET @GodownWiseCashLedger = isnull((SELECT def_value   
                          FROM tbl_app_config_var   
                          WHERE var_name = 'LGT_IS_GODOWNWISE_CASHLEDGER'),0);  
 
	 					  
	 IF @GodownWiseCashLedger = 1 
  BEGIN                          
	select top 1  @creditLedgerrowid=ISNULL(branches2ledgers,0) from tbl_branch with (nolock) where row_id =@LoginGodownId --@LoginBranchID                            
  END
  
  					                                            
   IF @creditLedgerrowid = 0 
  BEGIN                                      
  select top 1  @creditLedgerrowid=branches2ledgers from tbl_branch with (nolock) where row_id =@LoginBranchID                                           
    END                                      
  
           
   set @cramt =sum(@DDRAMOUNT+@HAMALIAMT)         
        
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)                                          
   values (@vdetails_row_id, @cramt,@vmaster_row_id, @creditLedgerrowid,@Credit_RowID,'Credit')                                          
            
end              
              
end        
   