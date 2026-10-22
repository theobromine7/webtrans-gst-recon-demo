 
/****** Object:  StoredProcedure [dbo].[lgt_sp_extended_postSaveLhsEntity]    Script Date: 7/19/2024 1:54:18 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_account_posting_lhs_purchase') and type = 'P')
	drop procedure lgt_sp_account_posting_lhs_purchase;
go	
    
CREATE procedure [dbo].[lgt_sp_account_posting_lhs_purchase] (                      
             
  @nLhsHeadRowId int ,--=268699487,                      
 @lIsNewLhsEntry bit,--=0,                         
 @nLoginBranchRowId int ,--=268436457,                        
 @sFinancialYear varchar(4),--='2024' ,                         
 @sLhsJsonEntity varchar(max)                     
 )                  
as                      
begin                       
  declare @sCustomErrMsg varchar(500) = ''                       
  declare @chlnrowid as int, @chaln_id as varchar(20)  
  declare @notApplyadvanceposting int;
  select @notApplyadvanceposting=def_value from TBL_APP_CONFIG_VAR where var_name='Lgt_Is_StopAdvancePosting';
  set @notApplyadvanceposting=ISNULL(@notApplyadvanceposting,0);

  set @chaln_id = cast(json_value(@sLhsJsonEntity,'$.lhsCharges.Challanid')   as int) ; 

      declare @TdsAmount float=0 ,@TdsLedger int;

select @TdsAmount =isnull(tds_amount,0) from tbl_lhs_head where row_id=@nLhsHeadRowId                 
                      
  declare @chal_type2app_elm int,@chal_sale_sub_type varchar(10)  ,@siteid float,@vch_remarks varchar(450);                                    
  set @siteid =1                         
   --start for challen_head,challan_details,challan_documents                         
                        
  declare @chlndate as datetime, @total_amount float   , @colldelamt float                     
   ,@chal_createdby2branch int ,@chal_createdfor2bus_acc int, @chal_createdfor2bus_dept int,                       
   @chal_createdby2user int ,                      
   @chal_for2bus_cust int, @vehicle_no  varchar(200),@lhsno varchar(20), @frombr varchar(250), @tobranch varchar(250)                      
                      
  select @lhsno = Lhs_no, @chlndate = create_dt,@chal_createdby2branch = lhs_org_br2branch,                      
    @chal_createdfor2bus_acc = lhs_created2bus_acc                      
    ,@chal_createdfor2bus_dept = lhs_created2bus_dept , @chal_createdby2user = lhs_create2user,                      
    @vehicle_no = VEh_NO,@chal_for2bus_cust = lhs_veh_vendor2bus_cust                      
   from tbl_lhs_head WITH (NOLOCK) where row_id= @nLhsHeadRowId                      
                    
                      
   declare  @voucherdetail2ledgers as int=0,@Vendorledger as int=0                      
   select  top 1 @Vendorledger = isnull((select bus_cust_ledger2ledgers from tbl_bus_cust  with(nolock)                      
        where row_id =  @chal_for2bus_cust ),0)                      
                         
   if @Vendorledger =0                      
   begin                      
  set @sCustomErrMsg = replace('Lhs Vendor not linked with the Ledger , save process aborted','{0}',                      
  @lhsno);                      
   goto Custom_Error_Exit;                      
   end     
   
    if not exists
   (
   select 1 from tbl_ledgers where row_id=@Vendorledger
   )
   begin                        
  set @sCustomErrMsg = replace('Link Ledger for vendor not exist in ledger master  , save process aborted','{0}',                        
  @lhsno);                        
   goto Custom_Error_Exit;                        
   end  
       DECLARE @ChargeHeadNamem VARCHAR(200);
DECLARE @ErrorMessage NVARCHAR(500);

SELECT TOP 1
    @ChargeHeadNamem = c.title
FROM TBL_LHS_CHARGES l WITH (NOLOCK)
INNER JOIN TBL_CHRG_HEAD c WITH (NOLOCK)
    ON c.row_id = l.lhs_chrg_hd2chrg_hd
LEFT JOIN TBL_LEDGERS lg WITH (NOLOCK)
    ON lg.row_id = c.chrg_expenses2ledger
WHERE l.lhs_chrg_det2lhs_head = @nLhsHeadRowId
  AND l.lhs_chrg_bp2app_elm IN
  (
      SELECT row_id
      FROM tbl_App_list_elm WITH (NOLOCK)
      WHERE elm_ref = 'LHS_BOOKING'
  )
  AND l.lhs_chrg_hd2chrg_hd NOT IN
  (
      SELECT row_id
      FROM TBL_CHRG_HEAD WITH (NOLOCK)
      WHERE chrg_code IN ('@ADV','@BAL','@MUN','@BILTY','@TDS')
  )
  AND
  (
      ISNULL(c.chrg_expenses2ledger,0) = 0
      OR lg.row_id IS NULL
  );

SET @ErrorMessage = N'Ledger is not linked to Charge Head : '
                  + ISNULL(@ChargeHeadNamem, 'Unknown');
if(@ChargeHeadNamem is not null or ISNULL(@ChargeHeadNamem,'') <>'' )
begin
THROW 50001, @ErrorMessage, 1;   
end
   declare @lhscharges as table (rowseq int  , amount float, lhs_Charge_headrowid int,ledgerrowid int)                      
   delete from @lhscharges                      
  insert into @lhscharges select  ROW_NUMBER() OVER (ORDER BY l.row_id) as rowseq ,                      
         amount,lhs_chrg_hd2chrg_hd ,isnull( c.chrg_expenses2ledger ,0)                      
   from TBL_LHS_CHARGES l with (nolock) , tbl_chrg_head c with (nolock)                       
   where c.row_id = l.lhs_chrg_hd2chrg_hd and lhs_chrg_hd2chrg_hd                      
   NOT IN (SELECT ROW_ID FROM TBL_CHRG_HEAD with (nolock)  WHERE chrg_code IN ('@ADV','@BAL','@MUN','@BILTY','@TDS','@SEZ')) AND                      
   lhs_chrg_det2lhs_head= @nLhsHeadRowId and lhs_chrg_bp2app_elm                       
   in (select row_id from tbl_App_list_elm  with (nolock) where elm_ref ='LHS_BOOKING')                                     
    declare @ledgerDebitamt as table (voucherdetail2ledgers int, debitamt   float,debseq  int  )                      
      insert into @ledgerDebitamt select ledgerrowid,sum(amount) as amount ,                      
      ROW_NUMBER() OVER (ORDER BY ledgerrowid) as rowseq from @lhscharges  group by ledgerrowid                      
                      
  declare @ledgerNotlinkToChargehead as varchar(50)='ALLLINKED'                      
  set @ledgerNotlinkToChargehead = isnull((select top 1 c.title                       
    from @lhscharges l, tbl_chrg_head c  where l.ledgerrowid =0                       
    and c.row_id = lhs_Charge_headrowid),'ALLLINKED')                      
                      
   if @ledgerNotlinkToChargehead <>'ALLLINKED'                      
    begin                      
   set @sCustomErrMsg = replace('ChargeHead' +@ledgerNotlinkToChargehead + ' not linked with the Ledger                      
   , save process aborted','{0}', @lhsno);                      
    goto Custom_Error_Exit;                      
    end                      
             
  select @frombr = (select branch_name  from tbl_Branch b with (nolock) where exists                      
    (select  lhs_org_br2branch from tbl_lhs_head l with (nolock)                      
     where l.row_id = @nLhsHeadRowId and b.row_id =  l.lhs_org_br2branch))                      
              
			    declare @CheckIsFtl varchar(200)
			 select @CheckIsFtl=def_value from TBL_APP_CONFIG_VAR where var_name='JWF-LR-PAGE-TYPE'
			 if(@CheckIsFtl='FTL')
			 begin
  select @tobranch = (select city_name  from TBL_CITY b with (nolock)  where exists                       
    (select  lhs_city2city from tbl_lhs_head l with (nolock)                       
     where l.row_id = @nLhsHeadRowId and b.row_id =  l.lhs_city2city))                      
            end  
			else
			begin
			 select @tobranch = (select branch_name  from tbl_Branch b with (nolock)  where exists                       
    (select  lhs_final_br2branch from tbl_lhs_head l with (nolock)                       
     where l.row_id = @nLhsHeadRowId and b.row_id =  l.lhs_final_br2branch))
			end
  declare @totalchrgcount as int =0 , @startnumber as int =1                       
  declare @bpProc_rowid as int              
  set @bpProc_rowid =  dbo.rwf_fn_getAppListElmRowId ('LHS_BUSINESS_PROCESS','LHS_BOOKING')              
                
                        
  select @total_amount = sum(isnull(amount,0)),@totalchrgcount = count(*) from TBL_LHS_CHARGES WITH (NOLOCK)                       
     where lhs_chrg_hd2chrg_hd  NOT IN (SELECT ROW_ID FROM TBL_CHRG_HEAD with (nolock)  WHERE chrg_code                        
     IN ('@ADV','@BAL' ,'@MUN','@BILTY','@TDS','@SEZ')) AND lhs_chrg_det2lhs_head= @nLhsHeadRowId and lhs_chrg_bp2app_elm                      
    in (@bpProc_rowid)                      
                      
           --  select @total_amount= @total_amount +  isnull(@TdsAmount  ,0)       
                         
Declare @Debit_RowID int,@Credit_RowID int                      
declare  @NEWREFERENCE as int=268435682, @againstREFERENCE as int =268435683                    
set @Debit_RowID=268435687; set @Credit_RowID=268435634;                     
         
         
 if @lIsNewLhsEntry =1             
         
        
 begin                     
                      
  --Challen head challen_id generate Start                      
  exec lgt_sp_GetChallenHeadNumber @nLoginBranchRowId    , @chaln_id output                      
                       
   select @chlnrowid =  offset from tbl_rowids  with (updlock) where tbl_id = 122                                                                                                                 
   update tbl_rowids  set offset = offset +1  where tbl_id = 122                                                             
   select @chlnrowid = POWER(2,28)*@siteid + isnull(@chlnrowid,1)                        
                            
  insert  into tbl_challen_head (row_id, challen_id, create_dt, total_amount, chal_note                       
    ,chal_createdby2branch ,chal_createdfor2bus_acc, chal_createdfor2bus_dept, chal_createdby2user                      
    ,chal_type2app_elm , chal_for2bus_cust ,chal_doc_type2app_elm ,chal_sale_sub_type,                        
    inv_tot_amt ,vehicle_no, inv_type2app_elm,  is_edit,  _f_row_id,_f_obj_id)                      
                      
   VALUES  ( @chlnrowid,@chaln_id, @chlndate ,@total_amount , 'LHS_Challan'                      
    ,@chal_createdby2branch  ,@chal_createdfor2bus_acc  , @chal_createdfor2bus_dept  ,                       
  @chal_createdby2user ,268435627, @chal_for2bus_cust  ,268435627, 'PR',@total_amount,@vehicle_no,268435647,                      
   0,@nLhsHeadRowId,  46 )                      
                  
    declare @ChallenDOCUMENTS_RowId int                              
    --SELECT @ChallenDOCUMENTS_RowId=NEXT VALUE FOR seq_CHALLEN_DOCUMENTS;                        
      select @ChallenDOCUMENTS_RowId =  offset from tbl_rowids  with (updlock) where tbl_id = 124                                                                                            
   update tbl_rowids  set offset = offset +1  where tbl_id = 124                                                             
   select @ChallenDOCUMENTS_RowId = POWER(2,28)*@siteid + isnull(@ChallenDOCUMENTS_RowId,1)                        
                            
   insert  into TBL_CHALLEN_DOCUMENTS (row_id, document_id, document_fld, chal_docs2chal_head ,_f_row_id ,_f_obj_id )                      
    values(@ChallenDOCUMENTS_RowId,@lhsno,@nLhsHeadRowId,@chlnrowid,@nLhsHeadRowId,46)                      
                       
 while @startnumber <= @totalchrgcount                      
 begin                      
     declare @chrgamt float , @chrg_head_Rowid int                      
     select @chrgamt =isnull( amount,0),@chrg_head_Rowid = lhs_Charge_headrowid from @lhscharges where                       
     rowseq = @startnumber                      
     declare @ChallenDetail_RowId int   =0                           
     --SELECT @ChallenDetail_RowId=NEXT VALUE FOR seq_CHALLEN_details;                        
                       
     select @ChallenDetail_RowId =  offset from tbl_rowids  with (updlock) where tbl_id = 123                                                                                                                 
     update tbl_rowids  set offset = offset +1  where tbl_id = 123                                                             
     select @ChallenDetail_RowId = POWER(2,28)*@siteid + isnull(@ChallenDetail_RowId,1)                        
                    
    insert  into TBL_CHALLEN_DETAILS (                      
   row_id, charges_amount,  chal_charges2charg_head, chal_for2chal_head,                      
   chal_chrg_bp2app_elm ,document_id, createdate)                      
   values (@ChallenDetail_RowId ,@chrgamt  ,@chrg_head_Rowid,@chlnrowid,268435635,@nLhsHeadRowId,getdate())                      
                        
     set @startnumber = @startnumber +1              
   end              
                  
                         
  --end for challen_head,challan_details,challan_documents                       
                       
  --update gdm ,lhscharges                      
  update tbl_gdm_head set gdm_status2app_elm =268435489 ,gdm_state2app_elm=268435486 where                       
    exists (select lhs_gdm2gdm_head from TBL_LHS_DET  with (nolock) where lhs_det2lhs_head =@nLhsHeadRowId                       
    and tbl_gdm_head.row_id = lhs_gdm2gdm_head )                      
                          
   update TBL_LHS_CHARGES set lhs_chrg2challan_head = @chlnrowid                       
  where lhs_chrg_det2lhs_head= @nLhsHeadRowId and lhs_chrg_bp2app_elm                      
   in (@bpProc_rowid)                      
   --end update gdm ,lhscharges                        
   end----   if @lIsNewLhsEntry =1                    
 else              
   begin               
     set  @chlnrowid = (select top 1 lhs_chrg2challan_head from TBL_LHS_CHARGES where              
   lhs_chrg_det2lhs_head= @nLhsHeadRowId   and lhs_chrg_bp2app_elm    in (@bpProc_rowid)              
   group by lhs_chrg2challan_head)              
               
   if isnull( @chlnrowid,0) =0 begin --arc_05_08_2024        
   set  @chlnrowid = (select top 1 row_id from tbl_challen_head where _f_row_id= @nLhsHeadRowId   and _f_obj_id =46  )          
   end         
   update tbl_challen_head set total_amount = @total_amount where row_id = @chlnrowid              
            update TBL_LHS_CHARGES set lhs_chrg2challan_head = @chlnrowid          
     where lhs_chrg_det2lhs_head= @nLhsHeadRowId and lhs_chrg_bp2app_elm                      
    in (@bpProc_rowid)         
        
   end              
                    
                    
 -- ---start Purchase posting---   
   set @startnumber =1                         
   declare  @vmaster_row_id  as [int] =0,@vmaster2vouchertype as int =0                      
   ,@vch_doc_type2app_elm as int=0 ,@finYearID as int   =0  ,@reference_row_id int     ,@Parentreference_row_id int                     
                        
                        
   select @vch_doc_type2app_elm=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref = 'LHS'    AND                         
  list_elm2app_list IN (SELECT ROW_ID FROM TBL_APP_LIST  with (nolock)  WHERE LIST_REF ='CHALLAN_DOC_TYPE')                      
                      
   select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Purchase'  
   declare @JournalVoucherType int=0;
  select @JournalVoucherType=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Journal'                                    

                        
   select  top 1 @finYearID=row_id from TBL_FIN_YEAR with(nolock) where (YEAR(year1))= YEAR(@chlndate)-1                       
   and (YEAR(year2))= YEAR(@chlndate)                       
                         
               
    declare @gdmIds varchar(max)                                
     select   @gdmIds=COALESCE(@gdmIds + ', ', '')          
     + gdm_id  from tbl_lhs_head lhs , TBL_GDM_head hd  , tbl_lhs_det ld           
     where lhs.row_id = @nLhsHeadRowId and lhs.row_id = ld.lhs_det2lhs_head           
     and ld.lhs_gdm2gdm_head =hd.row_id                       
                             
      
   set @vch_remarks=' LHS NO.- ' + @lhsno +' VEH NO.- ' + isnull(@vehicle_no,'') +' , FROM ' +isnull(@frombr,'') +'   TO  '+ isnull(@tobranch,'')    + ' GDM NO: '+ isnull(@gdmIds ,'')         


   --set @vch_remarks=' LHS NO.- ' + @lhsno +' VEH NO.- ' + isnull(@vehicle_no,'') +' , FROM ' +@frombr +'   TO  '+ @tobranch                                    
                       
   set @vmaster_row_id =0                      
   select top 1 @vmaster_row_id=row_id from TBL_VMASTER with(nolock) where _f_row_id=@nLhsHeadRowId and _f_obj_id=46                          
    and vmaster2vouchertype =@vmaster2vouchertype and row_id >0 --Purchase                      
                      
  if   exists(select top 1 row_id from  tbl_vmaster  with(nolock) where row_id =@vmaster_row_id)                             
  begin    
	  --delete from [TBL_REFERENCE ] where ref_vch_no2voucherdetail in (select row_id from 
	  --TBL_VOUCHER_DETAIL where voucherdetail2vmaster=@vmaster_row_id   and row_id >0 )
	    delete from [TBL_REFERENCE ] where ref_vch_no2voucherdetail in (select row_id from 
	  TBL_VOUCHER_DETAIL where voucherdetail2vmaster in ( select row_id from tbl_vmaster where _f_row_id=@nLhsHeadRowId and _f_obj_id=46   and row_id >0 ) )
		
		--delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster=@vmaster_row_id   and row_id >0                            
		delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster in ( select row_id from tbl_vmaster where _f_row_id=@nLhsHeadRowId and _f_obj_id=46   and row_id >0 )                            
		--delete from tbl_vmaster where row_id =@vmaster_row_id        and row_id >0              
		delete from tbl_vmaster where _f_row_id=@nLhsHeadRowId and _f_obj_id=46       and row_id >0      
  end                      
                      
      set @vmaster_row_id =0                      
   select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                       
   update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                             
   select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)                                    
                           
     declare @MainVmasterRowid int;                 
   declare @series_id as varchar(50)                      
   Declare @tblseries_id table(InvoiceNumber varchar(50) )                        
   delete from @tblseries_id                      
   --insert into @tblseries_id(InvoiceNumber) exec lgt_sp_GetCashSeriesNumber @nLoginBranchRowId                           
   --SELECT @series_id=InvoiceNumber FROM @tblseries_id   
   EXEC lgt_sp_GetSeriesNumber  @nLoginBranchRowId,@series_id output
			
     set @MainVmasterRowid=     @vmaster_row_id;                       
     insert into   tbl_vmaster  (                      
      row_id, vch_date ,vch_remarks,  create_date,                       
      doc_num, vmaster2vouchertype ,vmaster2branch ,vmaster2busdept, vch_createdfor2bus_acc,                      
      vch_createdby2user ,vch_belongs2fin_year, vch_status2app_elm, series_id,                       
      vch_doc_type2app_elm, is_edit ,_f_row_id, _f_obj_id )                      
         values                      
      (@vmaster_row_id,@chlndate ,@vch_remarks,getdate(),@lhsno,@vmaster2vouchertype,                      
      @chal_createdby2branch   , @chal_createdfor2bus_dept,@chal_createdfor2bus_acc,                       
      @chal_createdby2user,@finYearID ,268435647                      
     ,@series_id,  @vch_doc_type2app_elm,0,@nLhsHeadRowId,46 )                      
                      
      declare @vdetails_row_id    as [int]                                                                                                                     
      select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                   
      update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                 
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
  ---credit to vendor ledger                      
                           
                     
  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
    ,vch_amt_type2app_elm,narration)                      
    values (@vdetails_row_id,@total_amount,@vmaster_row_id,@Vendorledger,@Credit_RowID,'Credit')                                    
                         
  select @Parentreference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                                             
     update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                                                                        
     select @Parentreference_row_id = POWER(2,28)*@siteid + isnull(@Parentreference_row_id,1)                                            
                       
   insert into [TBL_REFERENCE ](row_id,referenceid,amount,referencedate, ref_vch_no2voucherdetail,ref_branch2branch,                    
  ref_type2app_elm,amt_type2app_elm,party2Buscust,	parent_ref2Reference,
  Total_Received_Amount,Ref_FromDocument,_f_obj_id,_f_row_id)                                                    
     values (@Parentreference_row_id,@lhsno,@total_amount,@chlndate, @vdetails_row_id
	 ,@chal_createdby2branch,@NEWREFERENCE,@Credit_RowID,@chal_for2bus_cust,0,0,'LHS',46,@nLhsHeadRowId)                                               
                        
         --PostingFor Bilty And Munshiyana start            
     IF EXISTS (
    SELECT 1 
    FROM tbl_lhs_charges lc  
    INNER JOIN TBL_CHRG_HEAD chh  
        ON chh.row_id = lc.lhs_chrg_hd2chrg_hd
    WHERE lc.lhs_chrg_det2lhs_head = @nLhsHeadRowId 
      AND chh.chrg_code IN ('@MUN')
      AND ISNULL(lc.amount,0) > 0
)


BEGIN
declare @BiltyMunshiAmt float;


select @BiltyMunshiAmt=  sum(lc.amount) FROM tbl_lhs_charges lc  
    INNER JOIN TBL_CHRG_HEAD chh  
        ON chh.row_id = lc.lhs_chrg_hd2chrg_hd
    WHERE lc.lhs_chrg_det2lhs_head = @nLhsHeadRowId 
      AND chh.chrg_code IN ('@MUN')
 --declare @vdetails_row_id    as [int]                                                                                                                     
      select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                   
      update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                 
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
              
			       set @vmaster_row_id =0                      
   select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133    ;                   
   update tbl_rowids  set offset = offset +1  where tbl_id = 133         ;                                                    
   select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)  ;                                  
                           
                      
  declare @series_id1 as varchar(50)                      
   Declare @tblseries_id1 table(InvoiceNumber varchar(50) )                        
   --delete from @tblseries_id                      
   --insert into @tblseries_id1(InvoiceNumber) exec lgt_sp_GetCashSeriesNumber @nLoginBranchRowId                           
   --SELECT @series_id1=InvoiceNumber FROM @tblseries_id1    
    EXEC lgt_sp_GetSeriesNumber  @nLoginBranchRowId,@series_id1 output
   set @vch_remarks=  ' LHS NO.- ' + @lhsno +  'MUNSHIYANA PAID.- '  +' VEH NO.- ' + isnull(@vehicle_no,'') +' , FROM ' +isnull(@frombr,'') +'   TO  '+ isnull(@tobranch,'')    + ' GDM NO: '+ isnull(@gdmIds ,'')         
  
     insert into   tbl_vmaster  (                      
      row_id, vch_date ,vch_remarks,  create_date,                       
      doc_num, vmaster2vouchertype ,vmaster2branch ,vmaster2busdept, vch_createdfor2bus_acc,                      
      vch_createdby2user ,vch_belongs2fin_year, vch_status2app_elm, series_id,                       
      vch_doc_type2app_elm, is_edit ,_f_row_id, _f_obj_id )                      
         values                      
      (@vmaster_row_id,@chlndate ,@vch_remarks,getdate(),@lhsno,@JournalVoucherType,                      
      @chal_createdby2branch   , @chal_createdfor2bus_dept,@chal_createdfor2bus_acc,                       
      @chal_createdby2user,@finYearID ,268435647                      
     ,@series_id1,  @vch_doc_type2app_elm,0,@nLhsHeadRowId,46 ) 
                     
  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
    ,vch_amt_type2app_elm,narration)                      
    values (@vdetails_row_id,@BiltyMunshiAmt,@vmaster_row_id,@Vendorledger,@Debit_RowID,'Debit')

	  select @Parentreference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                                             
     update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                                                                        
     select @Parentreference_row_id = POWER(2,28)*@siteid + isnull(@Parentreference_row_id,1)                                            
                       
   insert into [TBL_REFERENCE ](row_id,referenceid,amount,referencedate, ref_vch_no2voucherdetail,ref_branch2branch,                    
  ref_type2app_elm,amt_type2app_elm,party2Buscust,	parent_ref2Reference,
  Total_Received_Amount,Ref_FromDocument,_f_obj_id,_f_row_id)                                                    
     values (@Parentreference_row_id,@lhsno,@BiltyMunshiAmt,@chlndate, @vdetails_row_id
	 ,@chal_createdby2branch,@againstREFERENCE,@Debit_RowID,@chal_for2bus_cust,0,0,'LHS',46,@nLhsHeadRowId)   


    DECLARE 
        @ChargeLedger INT,
        @ChargeAmount FLOAT,
        @ChargeName VARCHAR(100)

    DECLARE curCharge CURSOR FOR
        SELECT 
            chh.chrg_expenses2ledger,   
            SUM(ISNULL(lc.amount,0)) AS TotalAmount,
            MAX(chh.title)
        FROM tbl_lhs_charges lc  
        INNER JOIN TBL_CHRG_HEAD chh  
            ON chh.row_id = lc.lhs_chrg_hd2chrg_hd
        WHERE lc.lhs_chrg_det2lhs_head = @nLhsHeadRowId 
          AND chh.chrg_code IN ('@MUN')
          AND ISNULL(lc.amount,0) > 0
        GROUP BY chh.chrg_expenses2ledger   

    OPEN curCharge
    FETCH NEXT FROM curCharge 
    INTO @ChargeLedger, @ChargeAmount, @ChargeName

    WHILE @@FETCH_STATUS = 0
    BEGIN

        IF @ChargeLedger IS NULL
           OR NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @ChargeLedger)
        BEGIN
            SET @sCustomErrMsg = 
                'Ledger not defined for charge: ' + ISNULL(@ChargeName,'')
            GOTO Custom_Error_Exit
        END

        SELECT @vdetails_row_id = offset 
        FROM tbl_rowids WITH (UPDLOCK) 
        WHERE tbl_id = 134;

        UPDATE tbl_rowids 
        SET offset = offset + 1  
        WHERE tbl_id = 134;

        SELECT @vdetails_row_id = POWER(2,28)*@siteid + ISNULL(@vdetails_row_id,1);


        INSERT INTO TBL_VOUCHER_DETAIL
        (
            row_id,
            amount,
            voucherdetail2vmaster,
            voucherdetail2ledgers,
            vch_amt_type2app_elm,
            narration
        )
        VALUES
        (
            @vdetails_row_id,
            @ChargeAmount ,
            @vmaster_row_id,
            @ChargeLedger,
            @Credit_RowID,
            'Credit'
           
        )

        FETCH NEXT FROM curCharge 
        INTO @ChargeLedger, @ChargeAmount, @ChargeName
    END

    CLOSE curCharge
    DEALLOCATE curCharge

END    
--bilty chrge start
   IF EXISTS (
    SELECT 1 
    FROM tbl_lhs_charges lc  
    INNER JOIN TBL_CHRG_HEAD chh  
        ON chh.row_id = lc.lhs_chrg_hd2chrg_hd
    WHERE lc.lhs_chrg_det2lhs_head = @nLhsHeadRowId 
      AND chh.chrg_code IN ('@BILTY')
      AND ISNULL(lc.amount,0) > 0
)


BEGIN
declare @BiltyAmt float;
   set @vch_remarks=  ' LHS NO.- ' + @lhsno +  'BILTY PAID.- '  +' VEH NO.- ' + isnull(@vehicle_no,'') +' , FROM ' +isnull(@frombr,'') +'   TO  '+ isnull(@tobranch,'')    + ' GDM NO: '+ isnull(@gdmIds ,'')         

select @BiltyAmt=  sum(lc.amount) FROM tbl_lhs_charges lc  
    INNER JOIN TBL_CHRG_HEAD chh  
        ON chh.row_id = lc.lhs_chrg_hd2chrg_hd
    WHERE lc.lhs_chrg_det2lhs_head = @nLhsHeadRowId 
      AND chh.chrg_code IN ('@BILTY')
 --declare @vdetails_row_id    as [int]                                                                                                                     
      select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                   
      update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                 
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
              
			       set @vmaster_row_id =0                      
   select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133    ;                   
   update tbl_rowids  set offset = offset +1  where tbl_id = 133         ;                                                    
   select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)  ;                                  
                           
                      
  declare @series_id3 as varchar(50)                      
   --Declare @tblseries_id3 table(InvoiceNumber varchar(50) )                        
   --delete from @tblseries_id                      
   --insert into @tblseries_id3(InvoiceNumber) exec lgt_sp_GetCashSeriesNumber @nLoginBranchRowId                           
   --SELECT @series_id3=InvoiceNumber FROM @tblseries_id3   
     EXEC lgt_sp_GetSeriesNumber  @nLoginBranchRowId,@series_id3 output
   set @vch_remarks=' LHS NO.- ' + @lhsno +' VEH NO.- ' + isnull(@vehicle_no,'') +' , FROM ' +isnull(@frombr,'') +'   TO  '+ isnull(@tobranch,'')    + ' GDM NO: '+ isnull(@gdmIds ,'')         
  
     insert into   tbl_vmaster  (                      
      row_id, vch_date ,vch_remarks,  create_date,                       
      doc_num, vmaster2vouchertype ,vmaster2branch ,vmaster2busdept, vch_createdfor2bus_acc,                      
      vch_createdby2user ,vch_belongs2fin_year, vch_status2app_elm, series_id,                       
      vch_doc_type2app_elm, is_edit ,_f_row_id, _f_obj_id )                      
         values                      
      (@vmaster_row_id,@chlndate ,@vch_remarks,getdate(),@lhsno,@JournalVoucherType,                      
      @chal_createdby2branch   , @chal_createdfor2bus_dept,@chal_createdfor2bus_acc,                       
      @chal_createdby2user,@finYearID ,268435647                      
     ,@series_id3,  @vch_doc_type2app_elm,0,@nLhsHeadRowId,46 ) 
                     
  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
    ,vch_amt_type2app_elm,narration)                      
    values (@vdetails_row_id,@BiltyAmt,@vmaster_row_id,@Vendorledger,@Debit_RowID,'Debit')

	  select @Parentreference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                                             
     update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                                                                        
     select @Parentreference_row_id = POWER(2,28)*@siteid + isnull(@Parentreference_row_id,1)                                            
                       
   insert into [TBL_REFERENCE ](row_id,referenceid,amount,referencedate, ref_vch_no2voucherdetail,ref_branch2branch,                    
  ref_type2app_elm,amt_type2app_elm,party2Buscust,	parent_ref2Reference,
  Total_Received_Amount,Ref_FromDocument,_f_obj_id,_f_row_id)                                                    
     values (@Parentreference_row_id,@lhsno,@BiltyAmt,@chlndate, @vdetails_row_id
	 ,@chal_createdby2branch,@againstREFERENCE,@Debit_RowID,@chal_for2bus_cust,0,0,'LHS',46,@nLhsHeadRowId)   


    DECLARE 
        @ChargeLedger1 INT,
        @ChargeAmount1 FLOAT,
        @ChargeName1 VARCHAR(100)

    DECLARE curCharge CURSOR FOR
        SELECT 
            chh.chrg_expenses2ledger,   
            SUM(ISNULL(lc.amount,0)) AS TotalAmount,
            MAX(chh.title)
        FROM tbl_lhs_charges lc  
        INNER JOIN TBL_CHRG_HEAD chh  
            ON chh.row_id = lc.lhs_chrg_hd2chrg_hd
        WHERE lc.lhs_chrg_det2lhs_head = @nLhsHeadRowId 
          AND chh.chrg_code IN ('@BILTY')
          AND ISNULL(lc.amount,0) > 0
        GROUP BY chh.chrg_expenses2ledger   

    OPEN curCharge
    FETCH NEXT FROM curCharge 
    INTO @ChargeLedger1, @ChargeAmount1, @ChargeName1

    WHILE @@FETCH_STATUS = 0
    BEGIN

        IF @ChargeLedger1 IS NULL
           OR NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @ChargeLedger1)
        BEGIN
            SET @sCustomErrMsg = 
                'Ledger not defined for charge: ' + ISNULL(@ChargeName1,'')
            GOTO Custom_Error_Exit
        END

        SELECT @vdetails_row_id = offset 
        FROM tbl_rowids WITH (UPDLOCK) 
        WHERE tbl_id = 134;

        UPDATE tbl_rowids 
        SET offset = offset + 1  
        WHERE tbl_id = 134;

        SELECT @vdetails_row_id = POWER(2,28)*@siteid + ISNULL(@vdetails_row_id,1);


        INSERT INTO TBL_VOUCHER_DETAIL
        (
            row_id,
            amount,
            voucherdetail2vmaster,
            voucherdetail2ledgers,
            vch_amt_type2app_elm,
            narration
        )
        VALUES
        (
            @vdetails_row_id,
            @ChargeAmount1 ,
            @vmaster_row_id,
            @ChargeLedger1,
            @Credit_RowID,
            'Credit'
           
        )

        FETCH NEXT FROM curCharge 
        INTO @ChargeLedger1, @ChargeAmount1, @ChargeName1
    END

    CLOSE curCharge
    DEALLOCATE curCharge

END  

--

--SEZ POSTING START

 IF EXISTS (
    SELECT 1 
    FROM tbl_lhs_charges lc  
    INNER JOIN TBL_CHRG_HEAD chh  
        ON chh.row_id = lc.lhs_chrg_hd2chrg_hd
    WHERE lc.lhs_chrg_det2lhs_head = @nLhsHeadRowId 
      AND chh.chrg_code IN ('@SEZ')
      AND ISNULL(lc.amount,0) > 0
)


BEGIN
declare @SEZAMT float;


select @SEZAMT=  sum(lc.amount) FROM tbl_lhs_charges lc  
    INNER JOIN TBL_CHRG_HEAD chh  
        ON chh.row_id = lc.lhs_chrg_hd2chrg_hd
    WHERE lc.lhs_chrg_det2lhs_head = @nLhsHeadRowId 
      AND chh.chrg_code IN ('@SEZ')
 --declare @vdetails_row_id    as [int]                                                                                                                     
      select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                   
      update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                 
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
              
			       set @vmaster_row_id =0                      
   select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133    ;                   
   update tbl_rowids  set offset = offset +1  where tbl_id = 133         ;                                                    
   select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)  ;                                  
                           
                      
  declare @series_id5 as varchar(50)                      
   Declare @tblseries_id5 table(InvoiceNumber varchar(50) )                        
   --delete from @tblseries_id                      
   --insert into @tblseries_id1(InvoiceNumber) exec lgt_sp_GetCashSeriesNumber @nLoginBranchRowId                           
   --SELECT @series_id1=InvoiceNumber FROM @tblseries_id1    
    EXEC lgt_sp_GetSeriesNumber  @nLoginBranchRowId,@series_id5 output
   set @vch_remarks=  ' LHS NO.- ' + @lhsno +  'SEZ PAID.- '  +' VEH NO.- ' + isnull(@vehicle_no,'') +' , FROM ' +isnull(@frombr,'') +'   TO  '+ isnull(@tobranch,'')    + ' GDM NO: '+ isnull(@gdmIds ,'')         
  
     insert into   tbl_vmaster  (                      
      row_id, vch_date ,vch_remarks,  create_date,                       
      doc_num, vmaster2vouchertype ,vmaster2branch ,vmaster2busdept, vch_createdfor2bus_acc,                      
      vch_createdby2user ,vch_belongs2fin_year, vch_status2app_elm, series_id,                       
      vch_doc_type2app_elm, is_edit ,_f_row_id, _f_obj_id )                      
         values                      
      (@vmaster_row_id,@chlndate ,@vch_remarks,getdate(),@lhsno,@JournalVoucherType,                      
      @chal_createdby2branch   , @chal_createdfor2bus_dept,@chal_createdfor2bus_acc,                       
      @chal_createdby2user,@finYearID ,268435647                      
     ,@series_id5,  @vch_doc_type2app_elm,0,@nLhsHeadRowId,46 ) 
                     
  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
    ,vch_amt_type2app_elm,narration)                      
    values (@vdetails_row_id,@SEZAMT,@vmaster_row_id,@Vendorledger,@Debit_RowID,'Debit')

	  select @Parentreference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                                             
     update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                                                                        
     select @Parentreference_row_id = POWER(2,28)*@siteid + isnull(@Parentreference_row_id,1)                                            
                       
   insert into [TBL_REFERENCE ](row_id,referenceid,amount,referencedate, ref_vch_no2voucherdetail,ref_branch2branch,                    
  ref_type2app_elm,amt_type2app_elm,party2Buscust,	parent_ref2Reference,
  Total_Received_Amount,Ref_FromDocument,_f_obj_id,_f_row_id)                                                    
     values (@Parentreference_row_id,@lhsno,@SEZAMT,@chlndate, @vdetails_row_id
	 ,@chal_createdby2branch,@againstREFERENCE,@Debit_RowID,@chal_for2bus_cust,0,0,'LHS',46,@nLhsHeadRowId)   


    DECLARE 
        @ChargeSEZLedger INT,
        @ChargeAmountSez FLOAT,
        @ChargeNameSez VARCHAR(100)

    DECLARE curCharge CURSOR FOR
        SELECT 
            chh.chrg_expenses2ledger,   
            SUM(ISNULL(lc.amount,0)) AS TotalAmount,
            MAX(chh.title)
        FROM tbl_lhs_charges lc  
        INNER JOIN TBL_CHRG_HEAD chh  
            ON chh.row_id = lc.lhs_chrg_hd2chrg_hd
        WHERE lc.lhs_chrg_det2lhs_head = @nLhsHeadRowId 
          AND chh.chrg_code IN ('@SEZ')
          AND ISNULL(lc.amount,0) > 0
        GROUP BY chh.chrg_expenses2ledger   

    OPEN curCharge
    FETCH NEXT FROM curCharge 
    INTO @ChargeSEZLedger, @ChargeAmountSez, @ChargeNameSez

    WHILE @@FETCH_STATUS = 0
    BEGIN

        IF @ChargeSEZLedger IS NULL
           OR NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @ChargeSEZLedger)
        BEGIN
            SET @sCustomErrMsg = 
                'Ledger not defined for charge: ' + ISNULL(@ChargeNameSez,'')
            GOTO Custom_Error_Exit
        END

        SELECT @vdetails_row_id = offset 
        FROM tbl_rowids WITH (UPDLOCK) 
        WHERE tbl_id = 134;

        UPDATE tbl_rowids 
        SET offset = offset + 1  
        WHERE tbl_id = 134;

        SELECT @vdetails_row_id = POWER(2,28)*@siteid + ISNULL(@vdetails_row_id,1);


        INSERT INTO TBL_VOUCHER_DETAIL
        (
            row_id,
            amount,
            voucherdetail2vmaster,
            voucherdetail2ledgers,
            vch_amt_type2app_elm,
            narration
        )
        VALUES
        (
            @vdetails_row_id,
            @ChargeAmountSez ,
            @vmaster_row_id,
            @ChargeSEZLedger,
            @Credit_RowID,
            'Credit'
           
        )

        FETCH NEXT FROM curCharge 
        INTO @ChargeSEZLedger, @ChargeAmountSez, @ChargeNameSez
    END

    CLOSE curCharge
    DEALLOCATE curCharge

END 
--SEZ POSTING END

--Additional Exp start

DECLARE @TripAdditionalExp FLOAT = 0,
        @TripAdditionalExpLedger INT = 0;


SELECT @TripAdditionalExp = SUM(ISNULL(ae.amount,0))
FROM TBL_LHS_ADDITIONAL_EXP ae
WHERE ae.lhs_addexp2lhs_head = @nLhsHeadRowId;


IF (ISNULL(@TripAdditionalExp,0) <> 0)
BEGIN

   
    SELECT top 1  @TripAdditionalExpLedger = ISNULL(def_value,0) 
    FROM TBL_APP_CONFIG_VAR 
    WHERE var_name = 'LGT_TRIP_ADDITIONAL_EXP_LEDGER';

    
    IF (@TripAdditionalExpLedger = 0)
    BEGIN
        SET @sCustomErrMsg = 'Ledger Not Available for Additional Charges Expense, save process aborted';
        GOTO Custom_Error_Exit;
    END
	
			       set @vmaster_row_id =0                      
   select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                       
   update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                             
   select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)                                    
                           
                      
   declare @series_id2 as varchar(50)                      
   --Declare @tblseries_id2 table(InvoiceNumber varchar(50) )                        
   --delete from @tblseries_id2                      
   --insert into @tblseries_id2(InvoiceNumber) exec lgt_sp_GetCashSeriesNumber @nLoginBranchRowId                           
   --SELECT @series_id2=InvoiceNumber FROM @tblseries_id2                         
        EXEC lgt_sp_GetSeriesNumber  @nLoginBranchRowId,@series_id2 output            
     insert into   tbl_vmaster  (                      
      row_id, vch_date ,vch_remarks,  create_date,                       
      doc_num, vmaster2vouchertype ,vmaster2branch ,vmaster2busdept, vch_createdfor2bus_acc,                      
      vch_createdby2user ,vch_belongs2fin_year, vch_status2app_elm, series_id,                       
      vch_doc_type2app_elm, is_edit ,_f_row_id, _f_obj_id )                      
         values                      
      (@vmaster_row_id,@chlndate ,@vch_remarks,getdate(),@lhsno,@vmaster2vouchertype,                      
      @chal_createdby2branch   , @chal_createdfor2bus_dept,@chal_createdfor2bus_acc,                       
      @chal_createdby2user,@finYearID ,268435647                      
     ,@series_id2,  @vch_doc_type2app_elm,0,@nLhsHeadRowId,46 ) 
   
    SELECT @vdetails_row_id = offset 
    FROM tbl_rowids WITH (UPDLOCK) 
    WHERE tbl_id = 134;

    UPDATE tbl_rowids 
    SET offset = offset + 1  
    WHERE tbl_id = 134;

    SELECT @vdetails_row_id = POWER(2,28)*@siteid + ISNULL(@vdetails_row_id,1);

    
    INSERT INTO TBL_VOUCHER_DETAIL 
    (
        row_id,
        amount,
        voucherdetail2vmaster,
        voucherdetail2ledgers,
        vch_amt_type2app_elm,
        narration
    )                                    
    VALUES 
    (
        @vdetails_row_id,
        @TripAdditionalExp,
        @vmaster_row_id,
        @TripAdditionalExpLedger,
        @Debit_RowID,
        'DEBIT'
    ); 

	  select @Parentreference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                                             
     update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                                                                        
     select @Parentreference_row_id = POWER(2,28)*@siteid + isnull(@Parentreference_row_id,1)                                            
                       
   insert into [TBL_REFERENCE ](row_id,referenceid,amount,referencedate, ref_vch_no2voucherdetail,ref_branch2branch,                    
  ref_type2app_elm,amt_type2app_elm,party2Buscust,	parent_ref2Reference,
  Total_Received_Amount,Ref_FromDocument,_f_obj_id,_f_row_id)                                                    
     values (@Parentreference_row_id,@lhsno,@TripAdditionalExp,@chlndate, @vdetails_row_id
	 ,@chal_createdby2branch,@NEWREFERENCE,@Credit_RowID,@chal_for2bus_cust,0,0,'LHS',46,@nLhsHeadRowId) 
  

    IF EXISTS (
        SELECT 1 
        FROM TBL_LHS_ADDITIONAL_EXP 
        WHERE lhs_addexp2lhs_head = @nLhsHeadRowId
    )
    BEGIN

        DECLARE 
            @AddExpLedger INT,
            @AddExpAmount FLOAT,
            @ChargeHeadName NVARCHAR(200);

        DECLARE curAddExp CURSOR FOR
            SELECT 
                ch.chrg_expenses2ledger,
                SUM(ISNULL(ae.amount,0)) AS TotalAmount,
                MAX(ch.title)
            FROM TBL_LHS_ADDITIONAL_EXP ae
            INNER JOIN tbl_chrg_head ch
                ON ae.exp2chrghead = ch.row_id
            WHERE ae.lhs_addexp2lhs_head = @nLhsHeadRowId
              AND ISNULL(ae.amount,0) > 0
            GROUP BY ch.chrg_expenses2ledger;

        OPEN curAddExp;
        FETCH NEXT FROM curAddExp 
        INTO @AddExpLedger, @AddExpAmount, @ChargeHeadName;

        WHILE @@FETCH_STATUS = 0
        BEGIN

            IF @AddExpLedger IS NULL
               OR NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @AddExpLedger)
            BEGIN
                SET @sCustomErrMsg = 
                    'Ledger Not Available for Additional Expense Charge Head ' 
                    + ISNULL(@ChargeHeadName,'');
                GOTO Custom_Error_Exit;
            END

            SELECT @vdetails_row_id = offset
            FROM tbl_rowids WITH (UPDLOCK)
            WHERE tbl_id = 134;

            UPDATE tbl_rowids
            SET offset = offset + 1
            WHERE tbl_id = 134;

            SELECT @vdetails_row_id = POWER(2,28)*@siteid + ISNULL(@vdetails_row_id,1);

            INSERT INTO TBL_VOUCHER_DETAIL
            (
                row_id,
                amount,
                voucherdetail2vmaster,
                voucherdetail2ledgers,
                vch_amt_type2app_elm,
                narration
            )
            VALUES
            (
                @vdetails_row_id,
                @AddExpAmount,
                @vmaster_row_id,
                @AddExpLedger,
                @Credit_RowID,
                'CREDIT'
            );

            FETCH NEXT FROM curAddExp 
            INTO @AddExpLedger, @AddExpAmount, @ChargeHeadName;
        END

        CLOSE curAddExp;
        DEALLOCATE curAddExp;

    END

END

--Tds Posting Start


if(@TdsAmount<> 0)
begin

    SELECT top 1  @TdsLedger = ISNULL(tm.tds_nature2ledger,0) 
    FROM tbl_lhs_head lh inner join TBL_BUS_CUST bc on bc.row_id=lh.lhs_veh_vendor2bus_cust
	inner join TBL_TDS_MASTER tds on tds.row_id=bc.tds2tds_mastr
	inner join TBL_TDS_NATURE tm on tm.row_id=tds.tds_master2tds_nature
    WHERE lh.row_id = @nLhsHeadRowId;

    
    IF (@TdsLedger = 0)
    BEGIN
        SET @sCustomErrMsg = 'Ledger Not Link to TDS, save process aborted';
        GOTO Custom_Error_Exit;
    END
	
	IF @TdsLedger IS NULL
               OR NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @TdsLedger)
            BEGIN
                SET @sCustomErrMsg = 
                    'Ledger Not Available for TDS '  + '';
                GOTO Custom_Error_Exit;
            END
			       set @vmaster_row_id =0                      
   select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                       
   update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                             
   select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)                                    
                           
                      
   declare @series_id4 as varchar(50)                      
   --Declare @tblseries_id4 table(InvoiceNumber varchar(50) )                        
   --delete from @tblseries_id4                      
   --insert into @tblseries_id4(InvoiceNumber) exec lgt_sp_GetCashSeriesNumber @nLoginBranchRowId                           
   --SELECT @series_id4=InvoiceNumber FROM @tblseries_id4   
           EXEC lgt_sp_GetSeriesNumber  @nLoginBranchRowId,@series_id4 output            

    set @vch_remarks=' LHS NO.- ' + @lhsno +  ' TDS ENTRY- '  + ' VEH NO.- ' + isnull(@vehicle_no,'') +' , FROM ' +isnull(@frombr,'') +'   TO  '+ isnull(@tobranch,'')    + ' GDM NO: '+ isnull(@gdmIds ,'')         
      
     insert into   tbl_vmaster  (                      
      row_id, vch_date ,vch_remarks,  create_date,                       
      doc_num, vmaster2vouchertype ,vmaster2branch ,vmaster2busdept, vch_createdfor2bus_acc,                      
      vch_createdby2user ,vch_belongs2fin_year, vch_status2app_elm, series_id,                       
      vch_doc_type2app_elm, is_edit ,_f_row_id, _f_obj_id )                      
         values                      
      (@vmaster_row_id,@chlndate ,@vch_remarks,getdate(),@lhsno,@JournalVoucherType,                      
      @chal_createdby2branch   , @chal_createdfor2bus_dept,@chal_createdfor2bus_acc,                       
      @chal_createdby2user,@finYearID ,268435647                      
     ,@series_id4,  @vch_doc_type2app_elm,0,@nLhsHeadRowId,46 ) 
   

      select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                   
      update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                 
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
                     
  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
    ,vch_amt_type2app_elm,narration)                      
    values (@vdetails_row_id,@TdsAmount,@vmaster_row_id,@Vendorledger,@Debit_RowID,'Debit')                                    
                         
  select @Parentreference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                                             
     update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                                                                        
     select @Parentreference_row_id = POWER(2,28)*@siteid + isnull(@Parentreference_row_id,1)                                            
                       
   insert into [TBL_REFERENCE ](row_id,referenceid,amount,referencedate, ref_vch_no2voucherdetail,ref_branch2branch,                    
  ref_type2app_elm,amt_type2app_elm,party2Buscust,	parent_ref2Reference,
  Total_Received_Amount,Ref_FromDocument,_f_obj_id,_f_row_id)                                                    
     values (@Parentreference_row_id,@lhsno,@TdsAmount,@chlndate, @vdetails_row_id
	 ,@chal_createdby2branch,@againstREFERENCE,@Debit_RowID,@chal_for2bus_cust,0,0,'LHS',46,@nLhsHeadRowId) 
	 

	 select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                   
      update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                 
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
                           
                     
  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
    ,vch_amt_type2app_elm,narration)                      
    values (@vdetails_row_id,@TdsAmount,@vmaster_row_id,@TdsLedger,@Credit_RowID,'Credit')    
 
  
end


--Tds Posting end

--Additional Exp end
     select  @vmaster_row_id =     @MainVmasterRowid;                       

   --loop for debit charges head wise    

   declare @totaldebitrecords as int =isnull( (select count(*) from @ledgerDebitamt),0)                      
                         
  while @startnumber <= @totaldebitrecords--charge head wise debit                      
  begin                      
       set @vdetails_row_id =0                      
                           
                             
        select @total_amount =  isnull( debitamt,0), @voucherdetail2ledgers =                      
       isnull( voucherdetail2ledgers,0)  from @ledgerDebitamt where debseq = @startnumber                       
                          
    if @total_amount <>0                       
     begin                        
        select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
        update tbl_rowids  set offset = offset +1  where tbl_id = 134                         
        select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
                      
    insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
    ,vch_amt_type2app_elm,narration)                                    
    values (@vdetails_row_id,@total_amount,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'DEBIT')                        
                      
     end                      
                      
       set @startnumber =@startnumber +1                      
   end--reference insert pending                      
 --end purchase posting                      
                      
                      
                      
 --start advance posting 

 if(@notApplyadvanceposting <> 1)
 begin
  select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Payment'                                    
  set @vmaster_row_id =0                      
  select top 1 @vmaster_row_id=  row_id from TBL_VMASTER with(nolock) where _f_row_id=@nLhsHeadRowId and _f_obj_id=46         
   and vmaster2vouchertype =@vmaster2vouchertype    and row_id >0                  
                      
  if   exists(select top 1 row_id from  tbl_vmaster  with(nolock) where row_id =@vmaster_row_id)                             
  begin  ----need to check for multiple advances 
	delete from [TBL_REFERENCE ] where ref_vch_no2voucherdetail in (select row_id from tBL_VOUCHER_DETAIL 
	where voucherdetail2vmaster in (select row_id                     
    from TBL_VMASTER with(nolock) where _f_row_id=@nLhsHeadRowId and _f_obj_id=46
	and vmaster2vouchertype =@vmaster2vouchertype and row_id >0  ) )  

    delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster in (select row_id                     
    from TBL_VMASTER with(nolock) where _f_row_id=@nLhsHeadRowId and _f_obj_id=46                          
    and vmaster2vouchertype =@vmaster2vouchertype and row_id >0  )                    
  delete from tbl_vmaster where   _f_row_id=@nLhsHeadRowId and _f_obj_id=46                          
    and vmaster2vouchertype =@vmaster2vouchertype   and row_id >0                 
  end                       
                   
                     
  select @colldelamt = isnull(sum(isnull(amount,0)),0)  from TBL_LHS_CHARGES WITH (NOLOCK)                       
     where lhs_chrg_hd2chrg_hd    IN (SELECT ROW_ID FROM TBL_CHRG_HEAD with (nolock)  WHERE chrg_code                        
     IN ('@DED','@DEC')) AND lhs_chrg_det2lhs_head= @nLhsHeadRowId and lhs_chrg_bp2app_elm                      
    in (@bpProc_rowid)             
            
             
 DECLARE @Payrowid as int =  dbo.rwf_fn_getAppListElmRowId  ('BILL_RECEIPT_TYPES' ,'CASH')                
 declare @rcpttype as int = dbo.rwf_fn_getAppListElmRowId ('BILL_TYPE','PAYMENT')              
            
   declare @advanceamt as table ([lhs_advance2lhs_head] int,[amount] float                      
     ,[pay_mode2app_list_elm] int  ,[pay_date] datetime ,[payable_at2branch] int                      
     ,[cheque_or_trans_id] varchar(200) ,[cheque_or_trans_date] datetime                       
     ,[bank_name2ledger] int  ,[remark] varchar(250),rowseq   int)                      
                              
   insert into @advanceamt            
                         
  select[lhs_advance2lhs_head] ,      
    --CASE WHEN @Payrowid = [pay_mode2app_list_elm] THEN                
  --[amount] +@colldelamt ELSE [amount] END AS [amount],          
  [amount],          
  [pay_mode2app_list_elm] ,[pay_date]                          
  ,[payable_at2branch] ,[cheque_or_trans_id] ,[cheque_or_trans_date]                          
  ,[bank_name2ledger] ,[remark],ROW_NUMBER() OVER (ORDER BY [lhs_advance2lhs_head]) as rowseq                          
  from [tbl_lhs_advance] WITH (NOLOCK)  where [lhs_advance2lhs_head]= @nLhsHeadRowId                            
                                
                  
             
 declare @totaladvcrecords as int  =isnull( (select count(*) from @advanceamt ) ,0)                 
        declare @rowseq_cash as int           
 set   @rowseq_cash = (select top 1 rowseq from @advanceamt a  where          
    [lhs_advance2lhs_head] = @nLhsHeadRowId  and [pay_mode2app_list_elm] = @Payrowid   )          
          
 update @advanceamt set [amount] =[amount] + @colldelamt where           
    [lhs_advance2lhs_head] in (select   [lhs_advance2lhs_head] from @advanceamt a  where          
    [lhs_advance2lhs_head] = @nLhsHeadRowId  and [pay_mode2app_list_elm] = @Payrowid  )          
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
   select @nLhsHeadRowId ,@colldelamt ,@Payrowid ,@chlndate                      
   ,@chal_createdby2branch ,'' ,null                      
   ,null ,null,@totaladvcrecords +1 as rowseq                     
   set @totaladvcrecords    =isnull( (select count(*) from @advanceamt ) ,0)                 
                  
   end                
            
   set @colldelamt =0 ---AS  already added in amount if cash __3_jul_24            
                    
  declare @BILLRECEIPTS_row_id    as [int] =0 ,@BILLRECEIPTStblID int  =131                                                                                                                 
  set @BILLRECEIPTS_row_id =isnull( (select top 1 row_id from TBL_BILL_RECEIPTS with (nolock)               
   where _f_obj_id = 46 and _f_row_id = @nLhsHeadRowId),0)              
              
  if @BILLRECEIPTS_row_id >0               
  begin              
   delete from tbl_bill_Challans_Det where bill_chal_det2bill_receipt in               
   (select row_id from TBL_BILL_RECEIPTS where            
   _f_obj_id = 46 and _f_row_id = @nLhsHeadRowId)              
   delete from TBL_BILL_RECEIPTS where row_id in (select row_id from TBL_BILL_RECEIPTS              
   where _f_obj_id = 46 and _f_row_id = @nLhsHeadRowId)              
  end              
  set @BILLRECEIPTS_row_id =0              
              
  while @startnumber <= @totaladvcrecords                      
  begin                       
                          
     --delete from @tblseries_id                      
     --insert into @tblseries_id(InvoiceNumber) exec lgt_sp_GetCashSeriesNumber @nLoginBranchRowId                           
     --SELECT @series_id=InvoiceNumber FROM @tblseries_id                         
           EXEC lgt_sp_GetSeriesNumber  @nLoginBranchRowId,@series_id output            
   
   declare  @vehvenodr as varchar(50)          
             
   select @vehvenodr = isnull((select cust_name from tbl_bus_cust  with(nolock)                        
        where row_id =  @chal_for2bus_cust ),'')           
           
        
    --set @vch_remarks='ADV PAY LHS NO.- ' + @lhsno                     
                        
    select @advamt = isnull(amount,0) ,@payable_at2branch = @chal_createdby2branch ,                      
      @paymode=  (select elm_ref from tbl_app_list_elm with(nolock)                       
      where row_id = [pay_mode2app_list_elm])                       
      ,@bankledgers = [bank_name2ledger],@pay_date = pay_date,@cheque_or_trans_id =                      
      cheque_or_trans_id ,@cheque_or_trans_date =cheque_or_trans_date,                      
      @pay_mode2app_list_elm =[pay_mode2app_list_elm] from @advanceamt                       
      where rowseq =@startnumber                       
         
   set @vch_remarks =''     

    --set @vch_remarks=  'LHS NO.-' + @lhsno +' ADVANCE PAID TO ' + @vehvenodr + ' FOR VEH NO.- ' + @vehicle_no       
  set @vch_remarks=' LHS NO.- ' + @lhsno +'  ADVANCE PAID TO VEH NO.- ' + isnull(@vehicle_no,'') +' , FROM ' +isnull(@frombr,'') +'   TO  '+ isnull(@tobranch,'')    + ' GDM NO: '+ isnull(@gdmIds ,'')         
        
       
   --set @vch_remarks='ADV PAY LHS NO.- ' + @lhsno  + ' ' + @paymode-- + ' ' + @bankledgers                     
                    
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
      @lhsno,@vmaster2vouchertype,@chal_createdby2branch                      
     , @chal_createdfor2bus_dept,@chal_createdfor2bus_acc, @chal_createdby2user,@finYearID ,                      
      268435647 ,@series_id,0,                        
      @vch_doc_type2app_elm,0,@nLhsHeadRowId,46)                      
                        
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
   ,party2Buscust,	parent_ref2Reference, Total_Received_Amount,Ref_FromDocument,_f_obj_id,_f_row_id)                                                    
   values (@reference_row_id,@lhsno,@advamt+@colldelamt,@chlndate,                     
   @vdetails_row_id,@chal_createdby2branch,@againstREFERENCE,@Debit_RowID,@chal_for2bus_cust,
   @Parentreference_row_id,0,'LHS',46,@nLhsHeadRowId)                 
               
			   Declare @totalrecvdRefamt1 as float 
	 set @totalrecvdRefamt1 =  (select sum(isnull(amount,0))
	  from [TBL_REFERENCE ] with (nolock) where parent_ref2Reference = @Parentreference_row_id) 

	  update [TBL_REFERENCE ] set Total_Received_Amount = @totalrecvdRefamt1 
	  where row_id= @Parentreference_row_id
	    
   if @paymode ='CASH'               
    begin               
     set @colldelamt =0 --not to post to other types              
    end              
 end                                                                             
                      
                    
                       
   --if @lIsNewLhsEntry =1                    
 begin                    
    --insert advc amt in billreceipts                  
  set @BILLRECEIPTS_row_id =0              
         select @BILLRECEIPTS_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @BILLRECEIPTStblID                                                                                                                       
    --   select @BILLRECEIPTS_row_id                    
    --select * from TBL_BILL_RECEIPTS where row_id = @BILLRECEIPTS_row_id                    
      update tbl_rowids  set offset = offset +1  where tbl_id = @BILLRECEIPTStblID                                                     
     -- select @BILLRECEIPTS_row_id = POWER(2,28)*@siteid + isnull(@BILLRECEIPTS_row_id,1)                           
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
    @bankledgers,0,@chal_createdby2branch,@nLhsHeadRowId,46 )                      
                         
      declare @BILLRECEIPTS_det_row_id    as [int] =0 ,@BILLRECEIPTSdettblID int=126                                                                                                                         
      select @BILLRECEIPTS_det_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @BILLRECEIPTSdettblID                                                                                                     
      update tbl_rowids  set offset = offset +1  where tbl_id = @BILLRECEIPTSdettblID                                                     
     -- select @BILLRECEIPTS_det_row_id = POWER(2,28)*@siteid + isnull(@BILLRECEIPTS_det_row_id,1)                           
      select @BILLRECEIPTS_det_row_id = next value for  seq_bill_challans_det                           
                          
     insert into tbl_bill_Challans_Det (row_id, amount, bill_chal_det2bill_receipt, bill_chal2challan,                      
     balance, tds ,excess_amt ,recd_amt )                      
     values     (@BILLRECEIPTS_det_row_id,@advamt,@BILLRECEIPTS_row_id,@chlnrowid  ,0,0,0,@advamt)                      
               
  end                     
                
   set @startnumber = @startnumber +1                      
  end                       
                  
                  
       
  ---                  
    declare @validmessage as varchar(150)            
  -- exec [lgt_sp_AccountPostingValidations] @vmaster_row_id,  @validmessage output             
  --  if len(@validmessage)>1                         
  --begin                          +
   --   set @sCustomErrMsg = replace(@validmessage,'{0}',   @lhsno);                          
   -- goto Custom_Error_Exit;                          
    --end 
	end
  --end advance posting  
  


  set @sCustomErrMsg =' LHS Save successfully in Voucher : ' + @series_id                      
                        
   goto Normal_Exit;                      
                      
Custom_Error_Exit:                      
   throw 50001, @sCustomErrMsg, 0;                      
                       
Normal_Exit:                      
                      
 end; 
 GO
