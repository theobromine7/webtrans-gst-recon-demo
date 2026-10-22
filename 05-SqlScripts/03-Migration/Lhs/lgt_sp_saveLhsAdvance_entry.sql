IF EXISTS (SELECT 1 FROM sys.objects WHERE name = 'lgt_sp_saveLhsAdvance_entry')
DROP PROCEDURE lgt_sp_saveLhsAdvance_entry;
GO

CREATE PROCEDURE lgt_sp_saveLhsAdvance_entry
(
    @AdvanceJson NVARCHAR(MAX),
    @nLoginUser INT,
    @nLoginBranch INT
)
AS
BEGIN
    SET NOCOUNT ON;

  DECLARE @Status INT = 1;
    DECLARE @Message VARCHAR(500) = 'Saved Successfully';

    BEGIN TRY

        BEGIN TRANSACTION;
		

    DECLARE @json TABLE
    (
        lhs_advance2lhs_head INT,
        amount DECIMAL(18,2),
        pay_mode2app_list_elm INT,
        pay_date DATE,
        payable_at2branch INT,
        cheque_or_trans_id VARCHAR(100),
        cheque_or_trans_date DATE,
        bank_name2ledger INT,
        remark VARCHAR(500),

        lhsrowid INT,
        existingfreight DECIMAL(18,2),
        newfreight DECIMAL(18,2),

        existingtotalamount DECIMAL(18,2),
        newtotalamount DECIMAL(18,2),

        pendingamount DECIMAL(18,2),
        newpendingamount DECIMAL(18,2),

        MainReferenceRowid INT,
        advancerefid INT,
        advvoucherdetailrowid INT,
        advvmasterrowid INT
    );

    INSERT INTO @json
    SELECT *
    FROM OPENJSON(@AdvanceJson)
    WITH (
        lhs_advance2lhs_head INT,
        amount DECIMAL(18,2),
        pay_mode2app_list_elm INT,
        pay_date DATE,
        payable_at2branch INT,
        cheque_or_trans_id VARCHAR(100),
        cheque_or_trans_date DATE,
        bank_name2ledger INT,
        remark VARCHAR(500),

        lhsrowid INT,
        existingfreight DECIMAL(18,2),
        newfreight DECIMAL(18,2),

        existingtotalamount DECIMAL(18,2),
        newtotalamount DECIMAL(18,2),

        pendingamount DECIMAL(18,2),
        newpendingamount DECIMAL(18,2),

        MainReferenceRowid INT,
        advancerefid INT,
        advvoucherdetailrowid INT,
        advvmasterrowid INT
    );

   
    DECLARE 
        @lhsrowid INT,
        @newfreight DECIMAL(18,2),
        @newtotalamount DECIMAL(18,2),
        @newpendingamount DECIMAL(18,2),
        @MainReferenceRowid INT,
        @advancerefid INT
		,  @advvoucherdetailrowid INT,
    @advvmasterrowid INT,@AdvanceAmountCount INT;

    SELECT TOP 1
        @lhsrowid = lhsrowid,
        @newfreight = newfreight,
        @newtotalamount = newtotalamount,
        @newpendingamount = newpendingamount,
        @MainReferenceRowid = MainReferenceRowid,
        @advancerefid = advancerefid,
		 @advvoucherdetailrowid = advvoucherdetailrowid,
    @advvmasterrowid = advvmasterrowid
    FROM @json;
	declare @isAllowToProcessed int=0
		SELECT @isAllowToProcessed=isnull(is_not_allow ,0) from [TBL_REFERENCE ] where row_id=@MainReferenceRowid
		IF @isAllowToProcessed =1
        BEGIN
            SET @Status = 0;
            SET @Message = ' This LHPPV No Are used in Payment Entry Before this Please Approve That Payment Entry';
            --THROW 50001, @Message, 1;
			SET @Status = 0;
SET @Message = ' This LHPPV No Are used in Payment Entry Before this Please Approve That Payment Entry';

ROLLBACK TRANSACTION;

SELECT @Status AS Status, @Message AS Message;
RETURN;
        END
  

SELECT @AdvanceAmountCount = COUNT(*)
FROM @json
WHERE ISNULL(amount, 0) > 0;
    INSERT INTO TBL_LHS_ADVANCE
    (
        row_id,
        lhs_advance2lhs_head,
        amount,
        pay_mode2app_list_elm,
        pay_date,
        payable_at2branch,
        cheque_or_trans_id,
        cheque_or_trans_date,
        bank_name2ledger,
        remark
		,entryfrom_advpage
    )
    SELECT
        NEXT VALUE FOR seq_lhs_advance,
        lhs_advance2lhs_head,
        amount,
        pay_mode2app_list_elm,
        pay_date,
        payable_at2branch,
        cheque_or_trans_id,
        cheque_or_trans_date,
        bank_name2ledger,
        remark
		,1
    FROM @json
    WHERE ISNULL(amount,0) > 0;   

	DECLARE @OldFreight float;


--SELECT @OldFreight = amount
--FROM TBL_LHS_CHARGES
--WHERE lhs_chrg_det2lhs_head = @lhsrowid
--  AND lhs_chrg_hd2chrg_hd = 268435583; -- Freight
   
--   UPDATE TBL_LHS_CHARGES
--SET amount = amount + (@newfreight - @OldFreight)
--WHERE lhs_chrg_det2lhs_head = @lhsrowid
--  AND lhs_chrg_hd2chrg_hd = 268435597; -- Advance
--    UPDATE chr
--    SET chr.amount = @newfreight
--    FROM TBL_LHS_CHARGES chr
--    WHERE chr.lhs_chrg_det2lhs_head = @lhsrowid
--      AND chr.lhs_chrg_hd2chrg_hd = 268435583;


--    UPDATE ref
--    SET ref.amount = @newtotalamount
--    FROM [TBL_REFERENCE ] ref
--    WHERE ref.row_id = @MainReferenceRowid;

--   declare @mainredetailRowid int;
--   select @mainredetailRowid =ref_vch_no2voucherdetail FROM [TBL_REFERENCE ] ref
--    WHERE ref.row_id = @MainReferenceRowid;
--	update TBL_VOUCHER_DETAIL set amount= @newtotalamount where row_id=@mainredetailRowid


	 --start advance posting 

 if(@AdvanceAmountCount >0)
 begin
  declare @bpProc_rowid as int  
    declare @chlnrowid as int, @chaln_id as varchar(20)  
	 declare @chal_type2app_elm int,@chal_sale_sub_type varchar(10)  ,@siteid float,@vch_remarks varchar(450);                                    
  set @siteid =1    
	select @chlnrowid =  offset from tbl_rowids  with (updlock) where tbl_id = 122                                                                                                                 
   update tbl_rowids  set offset = offset +1  where tbl_id = 122                                                             
   select @chlnrowid = POWER(2,28)*@siteid + isnull(@chlnrowid,1)   
  set @bpProc_rowid =  dbo.rwf_fn_getAppListElmRowId ('LHS_BUSINESS_PROCESS','LHS_BOOKING') 
  declare  @vmaster_row_id  as [int] =0,@vmaster2vouchertype as int =0                      
   ,@vch_doc_type2app_elm as int=0 ,@finYearID as int   =0  ,@reference_row_id int     ,@Parentreference_row_id int                     
     Declare @Debit_RowID int,@Credit_RowID int                      
declare  @NEWREFERENCE as int=268435682, @againstREFERENCE as int =268435683  
set @Parentreference_row_id=@MainReferenceRowid;
set @Debit_RowID=268435687; set @Credit_RowID=268435634;                      
          declare @chlndate as datetime, @total_amount float   , @colldelamt float                     
   ,@chal_createdby2branch int ,@chal_createdfor2bus_acc int, @chal_createdfor2bus_dept int,                       
   @chal_createdby2user int ,                      
   @chal_for2bus_cust int, @vehicle_no  varchar(200),@lhsno varchar(20), @frombr varchar(250), @tobranch varchar(250)  
   select @lhsno = Lhs_no, @chlndate = create_dt,@chal_createdby2branch = lhs_org_br2branch,                      
    @chal_createdfor2bus_acc = lhs_created2bus_acc                      
    ,@chal_createdfor2bus_dept = lhs_created2bus_dept , @chal_createdby2user = lhs_create2user,                      
    @vehicle_no = VEh_NO,@chal_for2bus_cust = lhs_veh_vendor2bus_cust                      
   from tbl_lhs_head WITH (NOLOCK) where row_id= @lhsrowid   
   select @vch_doc_type2app_elm=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref = 'LHS'    AND                         
  list_elm2app_list IN (SELECT ROW_ID FROM TBL_APP_LIST  with (nolock)  WHERE LIST_REF ='CHALLAN_DOC_TYPE')                      
                      
   select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Purchase'  
   declare @JournalVoucherType int=0;
  select @JournalVoucherType=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Journal'                                    

  select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Payment'                                    
  set @vmaster_row_id =0                      
  select top 1 @vmaster_row_id=  row_id from TBL_VMASTER with(nolock) where _f_row_id=@lhsrowid and _f_obj_id=46         
   and vmaster2vouchertype =@vmaster2vouchertype    and row_id >0                  
                      
  if   exists(select top 1 row_id from  tbl_vmaster  with(nolock) where row_id =@vmaster_row_id)                             
  begin  ----need to check for multiple advances 
	delete from [TBL_REFERENCE ] where ref_vch_no2voucherdetail in (select row_id from tBL_VOUCHER_DETAIL 
	where voucherdetail2vmaster in (select row_id                     
    from TBL_VMASTER with(nolock) where _f_row_id=@lhsrowid and _f_obj_id=46
	and vmaster2vouchertype =@vmaster2vouchertype and row_id >0  ) )  

    delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster in (select row_id                     
    from TBL_VMASTER with(nolock) where _f_row_id=@lhsrowid and _f_obj_id=46                          
    and vmaster2vouchertype =@vmaster2vouchertype and row_id >0  )                    
  delete from tbl_vmaster where   _f_row_id=@lhsrowid and _f_obj_id=46                          
    and vmaster2vouchertype =@vmaster2vouchertype   and row_id >0                 
  end                       
                   
                     
  select @colldelamt = isnull(sum(isnull(amount,0)),0)  from TBL_LHS_CHARGES WITH (NOLOCK)                       
     where lhs_chrg_hd2chrg_hd    IN (SELECT ROW_ID FROM TBL_CHRG_HEAD with (nolock)  WHERE chrg_code                        
     IN ('@DED','@DEC')) AND lhs_chrg_det2lhs_head= @lhsrowid and lhs_chrg_bp2app_elm                      
    in (@bpProc_rowid)             
            
      declare @totalchrgcount as int =0 , @startnumber as int =1                       
         
 DECLARE @Payrowid as int =  dbo.rwf_fn_getAppListElmRowId  ('BILL_RECEIPT_TYPES' ,'CASH')                
 declare @rcpttype as int = dbo.rwf_fn_getAppListElmRowId ('BILL_TYPE','PAYMENT')              
            
   declare @advanceamt as table ([lhs_advance2lhs_head] int,[amount] float                      
     ,[pay_mode2app_list_elm] int  ,[pay_date] datetime ,[payable_at2branch] int                      
     ,[cheque_or_trans_id] varchar(200) ,[cheque_or_trans_date] datetime                       
     ,[bank_name2ledger] int  ,[remark] varchar(250),rowseq   int)                      
                              
  -- insert into @advanceamt            
                         
  --select[lhs_advance2lhs_head] ,      
  --  --CASE WHEN @Payrowid = [pay_mode2app_list_elm] THEN                
  ----[amount] +@colldelamt ELSE [amount] END AS [amount],          
  --[amount],          
  --[pay_mode2app_list_elm] ,[pay_date]                          
  --,[payable_at2branch] ,[cheque_or_trans_id] ,[cheque_or_trans_date]                          
  --,[bank_name2ledger] ,[remark],ROW_NUMBER() OVER (ORDER BY [lhs_advance2lhs_head]) as rowseq                          
  --from [tbl_lhs_advance] WITH (NOLOCK)  where [lhs_advance2lhs_head]= @lhsrowid                            
                                
        insert into @advanceamt
(
    [lhs_advance2lhs_head],
    [amount],
    [pay_mode2app_list_elm],
    [pay_date],
    [payable_at2branch],
    [cheque_or_trans_id],
    [cheque_or_trans_date],
    [bank_name2ledger],
    [remark],
    rowseq
)

select
    [lhs_advance2lhs_head],

    SUM(ISNULL([amount],0)) as [amount],

    [pay_mode2app_list_elm],

    MAX([pay_date]) as [pay_date],

    [payable_at2branch],

    MAX([cheque_or_trans_id]) as [cheque_or_trans_id],

    MAX([cheque_or_trans_date]) as [cheque_or_trans_date],

    MAX([bank_name2ledger]) as [bank_name2ledger],

    MAX([remark]) as [remark],

    ROW_NUMBER() OVER
    (
        ORDER BY
        [pay_mode2app_list_elm],
        [payable_at2branch]
    ) as rowseq

from [tbl_lhs_advance] WITH (NOLOCK)

where [lhs_advance2lhs_head]= @lhsrowid

group by
    [lhs_advance2lhs_head],
    [pay_mode2app_list_elm],
    [payable_at2branch]
	
             
 declare @totaladvcrecords as int  =isnull( (select count(*) from @advanceamt ) ,0)                 
        declare @rowseq_cash as int           
 set   @rowseq_cash = (select top 1 rowseq from @advanceamt a  where          
    [lhs_advance2lhs_head] = @lhsrowid  and [pay_mode2app_list_elm] = @Payrowid   )          
          
 update @advanceamt set [amount] =[amount] + @colldelamt where           
    [lhs_advance2lhs_head] in (select   [lhs_advance2lhs_head] from @advanceamt a  where          
    [lhs_advance2lhs_head] = @lhsrowid  and [pay_mode2app_list_elm] = @Payrowid  )          
     and rowseq=@rowseq_cash        
      
 declare @totalCashrecords as int =                
  isnull((select count(*) from @advanceamt where [pay_mode2app_list_elm] =                
    @Payrowid),0)                
                
    declare @branches2ledgers int,@bankledgers int,@pay_mode2app_list_elm int                      
    declare @advamt   float,@payable_at2branch int,@paymode varchar(20)                      
    declare @pay_date datetime,@cheque_or_trans_id varchar(20) ,@cheque_or_trans_date datetime                      
                      
    set @startnumber = 1                  
                             
                     
   --select  @colldelamt as 'coll' , @totaladvcrecords as 'advc',@paymode as paymode  ,@totalCashrecords                
                  
  if @totalCashrecords =0 and @colldelamt >0                 
  begin                 
   insert into @advanceamt                       
   select @lhsrowid ,@colldelamt ,@Payrowid ,@chlndate                      
   ,@chal_createdby2branch ,'' ,null                      
   ,null ,null,@totaladvcrecords +1 as rowseq                     
   set @totaladvcrecords    =isnull( (select count(*) from @advanceamt ) ,0)                 
                  
   end                
            
   set @colldelamt =0 ---AS  already added in amount if cash __3_jul_24            
                    
  declare @BILLRECEIPTS_row_id    as [int] =0 ,@BILLRECEIPTStblID int  =131                                                                                                                 
  set @BILLRECEIPTS_row_id =isnull( (select top 1 row_id from TBL_BILL_RECEIPTS with (nolock)               
   where _f_obj_id = 46 and _f_row_id = @lhsrowid),0)              
              
  if @BILLRECEIPTS_row_id >0               
  begin              
   delete from tbl_bill_Challans_Det where bill_chal_det2bill_receipt in               
   (select row_id from TBL_BILL_RECEIPTS where            
   _f_obj_id = 46 and _f_row_id = @lhsrowid)              
   delete from TBL_BILL_RECEIPTS where row_id in (select row_id from TBL_BILL_RECEIPTS              
   where _f_obj_id = 46 and _f_row_id = @lhsrowid)              
  end              
  set @BILLRECEIPTS_row_id =0              
          select @lhsno =lh.lhs_no,@vehicle_no=vm.rto_no, @tobranch=finalbr.branch_name,@frombr=tobr.branch_name  from TBL_LHS_HEAD lh 
	left join TBL_VEHICLE_MASTER vm on vm.row_id=lh.veh_no2vehicle_master
	left join TBL_BRANCH finalbr on finalbr.row_id=lh.lhs_final_br2branch
	left join TBL_BRANCH tobr on tobr.row_id=lh.lhs_org_br2branch
	
	where lh.row_id= @lhsrowid
  set @vch_remarks=' LHS NO.- ' + @lhsno +'  ADVANCE PAID TO VEH NO.- ' + isnull(@vehicle_no,'') +' , FROM ' +isnull(@frombr,'') +'   TO  '+ isnull(@tobranch,'')  
          
  while @startnumber <= @totaladvcrecords                      
  begin                       
             declare @series_id as varchar(50)                      
                
                         
           EXEC lgt_sp_GetSeriesNumber  @nLoginBranch,@series_id output            
   
   declare  @vehvenodr as varchar(50)          
             
   select @vehvenodr = isnull((select cust_name from tbl_bus_cust  with(nolock)                        
        where row_id =  @chal_for2bus_cust ),'')           
           
        
    --set @vch_remarks='ADV PAY LHS NO.- ' + @lhsno                     
                        
    --select @advamt = isnull(amount,0) ,@payable_at2branch = @chal_createdby2branch ,                      
    --  @paymode=  (select elm_ref from tbl_app_list_elm with(nolock)                       
    --  where row_id = [pay_mode2app_list_elm])                       
    --  ,@bankledgers = [bank_name2ledger],@pay_date = pay_date,@cheque_or_trans_id =                      
    --  cheque_or_trans_id ,@cheque_or_trans_date =cheque_or_trans_date,                      
    --  @pay_mode2app_list_elm =[pay_mode2app_list_elm] from @advanceamt                       
    --  where rowseq =@startnumber    
	select
    @advamt = isnull(amount,0),
    @payable_at2branch = payable_at2branch,
    @paymode =
    (
        select elm_ref
        from tbl_app_list_elm with(nolock)
        where row_id = [pay_mode2app_list_elm]
    ),
    @bankledgers = [bank_name2ledger],
    @pay_date = pay_date,
    @cheque_or_trans_id = cheque_or_trans_id,
    @cheque_or_trans_date = cheque_or_trans_date,
    @pay_mode2app_list_elm =[pay_mode2app_list_elm]

from @advanceamt
where rowseq = @startnumber

   set @vch_remarks =''     

        
   
   declare @sCustomErrMsg varchar(max) 
    select @lhsno =lh.lhs_no,@vehicle_no=vm.rto_no, @tobranch=finalbr.branch_name,@frombr=tobr.branch_name  from TBL_LHS_HEAD lh 
	left join TBL_VEHICLE_MASTER vm on vm.row_id=lh.veh_no2vehicle_master
	left join TBL_BRANCH finalbr on finalbr.row_id=lh.lhs_final_br2branch
	left join TBL_BRANCH tobr on tobr.row_id=lh.lhs_org_br2branch
	
	where lh.row_id= @lhsrowid
  select @lhsno = Lhs_no, @chlndate = create_dt,@chal_createdby2branch = lhs_org_br2branch,                      
    @chal_createdfor2bus_acc = lhs_created2bus_acc                      
    ,@chal_createdfor2bus_dept = lhs_created2bus_dept , @chal_createdby2user = lhs_create2user,                      
    @vehicle_no = VEh_NO,@chal_for2bus_cust = lhs_veh_vendor2bus_cust                      
   from tbl_lhs_head WITH (NOLOCK) where row_id= @lhsrowid                      
           
  set @vch_remarks=' LHS NO.- ' + isnull(@lhsno,'') +'  ADVANCE PAID TO VEH NO.- ' + isnull(@vehicle_no,'') +' , FROM ' +isnull(@frombr,'') +'   TO  '+ isnull(@tobranch,'')  
          
                      
   declare  @voucherdetail2ledgers as int=0,@Vendorledger as int=0                      
   select  top 1 @Vendorledger = isnull((select bus_cust_ledger2ledgers from tbl_bus_cust  with(nolock)                      
        where row_id =  @chal_for2bus_cust ),0)                      
                         
  -- if @Vendorledger =0                      
  -- begin                      
  --set @sCustomErrMsg = replace('Lhs Vendor not linked with the Ledger , save process aborted','{0}',                      
  --@lhsno);                      
  -- goto Custom_Error_Exit;                      
  -- end  
  IF @Vendorledger =0 
        BEGIN
            SET @Status = 0;
            SET @Message = 'Lhs Vendor not linked with the Ledger , save process aborted';
           -- THROW 50001, @Message, 1;
			SET @Status = 0;
SET @Message = ' Lhs Vendor not linked with the Ledger , save process aborted';

ROLLBACK TRANSACTION;

SELECT @Status AS Status, @Message AS Message;
RETURN;
        END
                    
    set @vmaster_row_id =0                      
   if @advamt+@colldelamt > 0                       
   begin                      
    select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                                                                                                                 
    update tbl_rowids  set offset = offset +1  where tbl_id = 133                                     
    select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)                                    
                                 
                      
    insert into   tbl_vmaster  (                      
      row_id, vch_date ,vch_remarks, rdate ,infavour, chqno ,create_date, chqdate,                      
      doc_num, vmaster2vouchertype ,vmaster2branch ,vmaster2busdept, vch_createdfor2bus_acc,                      
      vch_createdby2user ,vch_belongs2fin_year, vch_status2app_elm, series_id, voucher_no ,                      
      vch_doc_type2app_elm, is_edit ,_f_row_id, _f_obj_id                      
      )                      
                      
     values                      
      (@vmaster_row_id,@pay_date ,@vch_remarks,null,'',@cheque_or_trans_id,getdate(),@cheque_or_trans_date,                      
      @lhsno,@vmaster2vouchertype,@payable_at2branch                      
     , @chal_createdfor2bus_dept,@chal_createdfor2bus_acc, @chal_createdby2user,@finYearID ,                      
      268435647 ,@series_id,0,                        
      @vch_doc_type2app_elm,0,@lhsrowid,46) 
	  
	  
        declare @vdetails_row_id int                 
      set @vdetails_row_id =0                      
      select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
      update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                 
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
                        
      set @branches2ledgers =0                      
                      
   if @paymode ='CASH' --credit posting cash                       
     begin                      
    select  @branches2ledgers=branches2ledgers from tbl_branch with (nolock)                      
    where row_id =@payable_at2branch                       
                      
    insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
     ,vch_amt_type2app_elm,narration)                                    
     values (@vdetails_row_id,@advamt+@colldelamt,@vmaster_row_id,@branches2ledgers,@Credit_RowID,'credit')                       
   end                      
   else  --credit posting bank                       
  begin                    
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
   ,vch_amt_type2app_elm,narration)                                    
   values (@vdetails_row_id,@advamt+@colldelamt,@vmaster_row_id,@bankledgers,@Credit_RowID,'credit')                                    
  end                      
                       
   set @vdetails_row_id =0                      
   select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
   update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                 
   select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
                            
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
   ,vch_amt_type2app_elm,narration)                                    
   values (@vdetails_row_id,@advamt+@colldelamt,@vmaster_row_id,@Vendorledger,@Debit_RowID,'debit')                                    
                            
   select @reference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                                             
   update tbl_rowids  set offset = offset +1  where tbl_id = 136                         
   select @reference_row_id = POWER(2,28)*@siteid + isnull(@reference_row_id,1)                                            
                       
   insert into [TBL_REFERENCE ](row_id,referenceid,amount,referencedate,
   ref_vch_no2voucherdetail,ref_branch2branch,          ref_type2app_elm,amt_type2app_elm
   ,party2Buscust,	parent_ref2Reference, Total_Received_Amount,Ref_FromDocument)                                                    
   values (@reference_row_id,@lhsno,@advamt+@colldelamt,@chlndate,                     
   @vdetails_row_id,@chal_createdby2branch,@againstREFERENCE,@Debit_RowID,@chal_for2bus_cust,
   @Parentreference_row_id,0,'LHS')                 
               
			   Declare @totalrecvdRefamt1 as float 
	 set @totalrecvdRefamt1 =  (select sum(isnull(amount,0))
	  from [TBL_REFERENCE ] with (nolock) where parent_ref2Reference = @Parentreference_row_id) 

	  update [TBL_REFERENCE ] set Total_Received_Amount = @totalrecvdRefamt1 
	  where row_id= @Parentreference_row_id
	    
   if @paymode ='CASH'               
    begin               
     set @colldelamt =0             
    end              
 end                                                                             
                      
                    
                    
 begin                    
                    
  set @BILLRECEIPTS_row_id =0              
         select @BILLRECEIPTS_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @BILLRECEIPTStblID                                                                                                                       
                       
      update tbl_rowids  set offset = offset +1  where tbl_id = @BILLRECEIPTStblID                                                     
                            
     select @BILLRECEIPTS_row_id = next value for  seq_bill_receipts                          
                          
      declare @bill_number varchar(20)                       
      EXEC lgt_sp_GetBillingRecieptNumber @chal_createdby2branch,@bill_number output                         
    --select top 10 * from tbl_bill_receipts                 
                      
    insert into tbl_bill_receipts (                      
    row_id, billdate ,receipt_type, chq_dt, chq_no, chq_bank, bill_number, [status],                      
    receipt_type2app_elm, bill_for2bus_cust, bill_type2app_elm, bill_createdfor2bus_acc,                       
    bill_createdfor2bus_dept, bill_createdby2user  ,total_inv_rec_amt, total_inv_est_amt, note,                       
    chq_bank2ledgers ,is_edit ,bill_recfor2branch, _f_row_id, _f_obj_id                      
     )                      
   values                       
    (@BILLRECEIPTS_row_id,@pay_date,'REC',@cheque_or_trans_date,@cheque_or_trans_id,'',@bill_number,0,                      
    @pay_mode2app_list_elm, @chal_for2bus_cust  ,(@rcpttype)                      
    ,@chal_createdfor2bus_acc,@chal_createdfor2bus_dept, @chal_createdby2user,@advamt,@advamt,@paymode,                      
    @bankledgers,0,@chal_createdby2branch,@lhsrowid,46 )                      
                         
      declare @BILLRECEIPTS_det_row_id    as [int] =0 ,@BILLRECEIPTSdettblID int=126                                                                                                                         
      select @BILLRECEIPTS_det_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @BILLRECEIPTSdettblID                                                                                                     
      update tbl_rowids  set offset = offset +1  where tbl_id = @BILLRECEIPTSdettblID                                                     
      select @BILLRECEIPTS_det_row_id = next value for  seq_bill_challans_det                           
                          
     insert into tbl_bill_Challans_Det (row_id, amount, bill_chal_det2bill_receipt, bill_chal2challan,                      
     balance, tds ,excess_amt ,recd_amt )                      
     values     (@BILLRECEIPTS_det_row_id,@advamt,@BILLRECEIPTS_row_id,@chlnrowid  ,0,0,0,@advamt)                      
               
  end                     
                
   set @startnumber = @startnumber +1                      
  end                       
                  
                  
       
               
    declare @validmessage as varchar(150)            
 
	end

	
	
	
	
	DECLARE @CurrentTotalAmount DECIMAL(18,2),
        @CurrentDebit DECIMAL(18,2),
        @CurrentPending DECIMAL(18,2);
		SELECT 
    @CurrentTotalAmount = ISNULL(AR.amount, 0)
FROM [TBL_REFERENCE ] AR WITH (UPDLOCK, HOLDLOCK)
WHERE AR.row_id = @MainReferenceRowid;

SELECT 
    @CurrentDebit = ISNULL(SUM(amount), 0)
FROM [TBL_REFERENCE ] WITH (NOLOCK)
WHERE parent_ref2Reference = @MainReferenceRowid
  AND ref_type2app_elm = 268435683;

  SET @CurrentPending = @CurrentTotalAmount - @CurrentDebit;
  IF @newpendingamount < 0 OR @CurrentPending < 0
BEGIN
    SET @Status = 0;
    SET @Message = 'LHPV No: ' + CAST(@lhsrowid AS VARCHAR) + 
                   ' - Payment already done from Receipt. Please refresh and try again.';

   -- THROW 50001, @Message, 1;
   SET @Status = 0;
SET @Message = 'LHPV No: ' + CAST(@lhsrowid AS VARCHAR) +' - Payment already done from Receipt. Please refresh and try again.';

ROLLBACK TRANSACTION;

SELECT @Status AS Status, @Message AS Message;
RETURN;
END
                   
      COMMIT TRANSACTION;

        SELECT 
            @Status AS Status,
            @Message AS Message;

    END TRY

    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

      
        SELECT 
            0 AS Status,
            ERROR_MESSAGE() AS Message,
            ERROR_LINE() AS ErrorLine;

    END CATCH                 
 end; 
 GO
