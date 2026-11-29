/* SWAYAMBHUUAT (WEBTRANS_SWAYAMBHUUAT) - Insert_LR_SP (legacy web JWF LR save): LR head and LR detail row ids from the shared
   sequences instead of tbl_rowids offsets (2026-10-27).

   Generated from this database's live Insert_LR_SP; ONLY these two blocks change (old lines kept as comments):
     LR head   : tbl_rowids tbl_id 20 offset  ->  next value for dbo.seq_lr_head   (now 368435460)
     LR detail : tbl_rowids tbl_id 25 offset  ->  next value for dbo.seq_lr_det    (now 368435461)
   Unchanged on purpose: LR charges (tbl_id 21 - the ORM uses the same tbl_rowids counter through
   jwf_sp_getNewRowId), walk-in party (224), number scheme (66), and the LR number (lr_id) logic.

   Manual edit instead of running this file: in Insert_LR_SP replace
       select @offsetvalue =  offset from tbl_rowids  with (updlock) where tbl_id = 20
       update tbl_rowids  set offset = offset +1  where tbl_id = 20
       select @row_id_1 = POWER(2,28)*@siteid + isnull(@offsetvalue,1)
   with
       select @row_id_1 = next value for dbo.seq_lr_head
   and
       select @offsetvalue =  offset from tbl_rowids  with (updlock) where tbl_id = 25
       update tbl_rowids  set offset = offset +1  where tbl_id = 25
       select @row_id_LR_details = POWER(2,28)*@siteid + isnull(@offsetvalue,1)
   with
       select @row_id_LR_details = next value for dbo.seq_lr_det

   Run with sqlcmd -I on WEBTRANS_SWAYAMBHUUAT. Re-generate if Insert_LR_SP was changed after 2026-10-27. */
set quoted_identifier on;
set ansi_nulls on;
go
ALTER PROCEDURE [dbo].[Insert_LR_SP]                                                                                                    
      (                                                                                                    
      @lr_id_2   [varchar](100),                                                                                                    
      @creation_dt_3   [datetime],                                                                                                    
      @grand_total_4   [float],                                                                                                    
      @invoice_value_7       [float],                                                                                                    
      @invoice_no_8    [varchar](2500),                                                                                                    
      @lr_total_qty_9 [float],                                                                                                    
      @lr_total_weight_10    [float],                                                                                                    
      @reference_no_11       [varchar](100),                                                                                                    
      @edit_enabled_12       [int],                                                                                                    
      @lr_create2user_13     [int],                                                                                                    
      @lr_coll_typ2coll_typ_14     [int],                                                                                                    
      @lr_cor2bc_cust_15     [int],                                                                                                    
      @lr_con2bc_cust_16     [int],                                                                                                    
      @lr_billingparty2bc_cust_17 [int],                                                                                                    
      @lr_to2branch_18       [int],                                                                                                    
      @lr_frm2branch_19      [int],                                                                                                    
      @lr_del_area2area_20   [int],                                                                                                    
      @lr_colled_at2area_21 [int],                                                                                                    
      @lr_created_at2branch_22     [int],                                                                                                    
      @lr_vehicle_type2app_elm_25 [int],                                                                                                    
      @lr_del_typ2app_elm_26       [int],                                                                                                    
      @lr_ops_status2app_elm_27    [int],                                                                                                    
      @lr_type2app_elm_28    [int],                                                                                                    
      @lr_current_br2site_29       [int],                                                                                                    
      @lr_payment_type2app_elm_30 [int],                                                                                                    
      @lr_created_for2account_31   [int],                                                                                                    
      @lr_created2bus_dept_34      [int],                                                                                                    
      @lr_coll_status2app_elm_35   [int],                                                    
      @lr_franchise2bus_cust_37    [int],                                                                   
     @lr_coll_addr2adderss_38     [int],                                                                             
      @lr_del_addr2address_39      [int],                                                                            
      @lr_state2app_elm_40   [int],                                                             
      @entry_date_41   [datetime],                                     
      @remarks_42      [varchar](2500),                                                                
      @spe_instruction [varchar](500)=null,                                  
      @inner_qty [integer]=null,                                                                  
    @airdet [varchar](500)=null,                                                   
     @receipt_mode [varchar](500)=null,                                                      
      @transport_mode [varchar](500)=null,                                                                                 
      @billing_station2branch_43   [int],                                                                                                    
      @stax_applicable_to2app_elm_44     [int],                                                                                                    
      @insurance_by2app_elm_45     [int],                                                                                                    
      @challan_no_46   [varchar](100),                                                 
      @foc_47    [float],                                                                                                    
      @esugamno_48     [varchar](50),                                                                                                    
      @insured_by2app_elm_49       [int],                                                                                                    
      @is_cod_51       [int],                                                                                         
      @lr_vehicle2vehicle_53       [int],                                                                                                    
      @reporting_date_54     [datetime],                                                                                                    
      @lr_payable2app_elm_55       [int],                                                                                                    
      @self_57   [int],                                                                                        
      @cc_attach_58    [int],                                                                                                    
    @lr_gdn2branch_59      [int],                                                                                                    
      @challan_date_60       [datetime],                                                                                                    
      @lr_cc_type2app_elm_61       [int],                                                                                
      @stationary_row_id_62 [int],                                                                                                    
      @branch_max_row_id_63 [int],                                                                                                    
      @Insert_LRdetails [varchar](max),                                                                                                    
      @Insert_Lrcharges [varchar](max),                                                                                                    
      @Stationary_Type [varchar](50) ,                                                                                                    
   @walkinconsignor [varchar] (500),                                                             
      @walkinconsignee [varchar] (500),                                                                                    
      @walkin_row_id [int],                                                                                                   
 @returnErrorMessage [varchar](500) output,                     
      @lr_id [varchar](100) output,                                      
      @lr_row_id [int],                                                                                               
   @mode [varchar](10)       ,                                                                                            
@lr_city2city int  ,                                                                                      
      @ser_tax decimal,                                                             
      @lr_tocity int ,                                            
      @quat_no varchar(max) =null   ,                            
      @lrdelat_type varchar(max)=null ,              
      @is_freegc       [int]=null                                                                                 
      )                                                                                             
AS                                                                                      
      
BEGIN                                                                                                    
      declare @siteid as [int]                                                                       
      set @siteid=1                                                                                                  
      declare @docTypeRowid as [int],@mAlfa_code as [varchar](50),@mSeriesType as [varchar](50),@branch_max_row_id as [int],@cur_id as [varchar](12)                                                                      
      declare @serLen as [int],@padded as [varchar](12),@padval as [int]                                    
      set @serLen=12                                                                                                 
        DECLARE @String VARCHAR(MAX) ;  
DECLARE @Delimiter CHAR(1) = ',';  
DECLARE @Position INT;  
                                                                                                
      --to generate lr_id                                                                                                         
      declare @row_id_1       as [int]                                                           
      declare @offsetvalue    as [int]                                                                                                    
      declare @new_row_id     as [nvarchar](100)                                                                                 
 BEGIN TRANSACTION                                                                                                    
  BEGIN TRY                                                        
                                                                                                    
    IF @mode='Insert'                                                                                                  
    BEGIN                                                                              
     if isnull( @lr_colled_at2area_21    ,0)=0      
  begin      
  set @lr_id=0;      
  rollback tran;      
  return -1;      
  end      
                                                                                              
----------       IF @Stationary_Type='POSTPRINTED'                                                                       
----------       BEGIN                                                                                                  
----------  select top 1 @docTypeRowid=doc_type_row_id,@mAlfa_code=alfa_code,@mSeriesType=series_type_elm_ref from vw_getseriesdetails  with (nolock) where Branch_row_id=@lr_frm2branch_19 and doc_type='LR' and status=1 order by stationary_row_id         
  
    
      
        
                                                        
                                                           
---------- IF @mAlfa_code<>'' AND @mSeriesType='ALFANUM'                                                                     
----------         BEGIN                                                              
----------            select top 1 @branch_max_row_id=br_max_row_id from vw_getmaxstationary with (nolock) where Br_row_id=@lr_frm2branch_19 and Doc_row_id=@docTypeRowid and alfa_code=@mAlfa_code                                                            
 
     
      
        
         
              
----------         END                                                         ELSE                                                                                 
----------         BEGIN                                                                                                    
----------select top 1 @branch_max_row_id=br_max_row_id from vw_getmaxstationary with (nolock) where Br_row_id=@lr_frm2branch_19 and Doc_row_id=@docTypeRowid                                                                                                  
  
----------         END                                                                                                   
                                     
----------         select @cur_id=cur_id+1 from TBL_BRANCH_MAX_IDS with (updlock) where row_id=@branch_max_row_id                                                                                                    
                                                          
----------         IF @mSeriesType='ALFANUM'                                                                                                    
----------         BEGIN                                                                                   
                                                                                                           
----------           IF @mAlfa_code<>''                                                 BEGIN                                                                                       
----------             set @padval=@serLen-(len(@cur_id)+len(@mAlfa_code))                                                                                                  
                                                                                              
----------             IF @padval>0                                                                                          
----------             BEGIN                                                                                                    
----------     set @padded=''                                                                                                    
----------               declare @i as [int]                                                                                                    
----------               set @i=0                                                                                            
                                                                                                      
----------               WHILE (@i<=@padval-1)                                                        
----------               BEGIN                                                                                                    
----------                 set @padded=@padded+'0'                                                                                                    
----------  set @i=@i+1                                                                        
----------               END                                                                                                    
                                                                                                                 
----------               set @lr_id_2=@mAlfa_code+@padded+@cur_id                                                                                                                             
----------             END                                                                                      
                   
----------           END                                                               
                   
----------         END                                                                                                   
                                                               
----------       END                                                                                
 --------      ELSE         
  declare @i as [int]                                                                                                    
          set @i=0              
 IF @Stationary_Type='autonum'                                                                                          
       BEGIN                                                                                                  
 declare @year as [char](2),@branch_id as varchar(3),@cntr as  varchar(10)                                                    
   --select @year=Right(Year(getDate()),2)   ---1 --arc01012016                                
      select @year=Right(Year(getDate()),2)  - 1                                                   
   select @branch_id=branch_id from tbl_branch with (updlock) where row_id=@lr_frm2branch_19                                                                                                    
                                                                                               
                                                                                               
  select @cntr=isnull(cntr,0)  from tbl_num_sch with (updlock) where src_tbl_id=20 and des_row_id=@lr_frm2branch_19 and rel_nm='lr_frm2branch'                                                                                                          
         select @cntr =  ltrim(isnull(@cntr,0))                                                                                               
          --arc0605-2015_if branch not set numscheme                                                                                            
           declare @NUM_ROW as int                                                                                            
   if ISNULL (@cntr,0) =0                                                                       
    begin                                                                                             
      set  @NUM_ROW = (select POWER(2,28) +offset from tbl_rowids where tbl_id = 66)                                                                  
    declare @valid as int                                                                                                
    set @valid = (select cntr from tbl_num_sch  where rel_nm  ='lr_frm2branch'                                                                                             
        and des_row_id = @lr_frm2branch_19 and src_tbl_id = 20 and des_tbl_id =12)                                                                                            
     if isnull(@valid ,0) =0                                                                                                
      begin                                                        
       insert into tbl_num_sch values( @NUM_ROW,20,12,'lr_frm2branch',@lr_frm2branch_19,1,GETDATE(),GETDATE())                                                                                             
       update tbl_rowids set offset = offset +1 where tbl_id = 66                                     
       set @cntr = 1                                                                                            
      end                                                                                             
        INSERT INTO TBL_ErrorMessage  select 11,11,11,11,11,11,GETDATE(),11,'',11,'GDMhead','GDM'                                            
   END                                                                                            
                                                                                            
                    
                            
         set @padval=@serLen-(len(@branch_id)+len(@cntr))                                                                                        
                                                                                                     
         IF @padval>0                                                       
         BEGIN                                                             
          set @padded=''                     
          set @i=0                                                                                                    
                                       
           WHILE (@i<=@padval-1)                                                   
           BEGIN                                                                                   
            set @padded=@padded+'0'                                                                                                    
            set @i=@i+1                                                                                                    
           END                                          
                                                                                                                                      
         END                                                                                          
                                                                                                           
         IF @padded<>''                                                                                        
           set @lr_id_2=@branch_id+@padded+@cntr                                                                                                    
         ELSE                                                                                                    
           set @lr_id_2=@year+@branch_id+@cntr                                                                                                    
   select @lr_id_2 =  ltrim(@lr_id_2)                                                                                                  
           update tbl_num_sch set cntr=cntr+1,updatedate=getdate() where src_tbl_id=20 and des_row_id=@lr_frm2branch_19                                                                                                  
                                                                                               
       END                                                                                               
       --Lr_id logic end                                                                                                  
                                                                                                         
       set @lr_id=  substring(ltrim(@lr_id_2),1,12)                           
 set @lr_id_2=  substring(ltrim(@lr_id_2),1,12)                                                                                                    
                                                                                                         
       --to generate rowid                                                                                                     
       -- LR head row id from the shared sequence seq_lr_head (2026-10-27), the same source the Angular / Ionic
  -- ORM uses, so a legacy save and an app save can never take the same row_id. Replaced:
  -- (old) select @offsetvalue =  offset from tbl_rowids  with (updlock) where tbl_id = 20
  -- (old) update tbl_rowids  set offset = offset +1  where tbl_id = 20
  -- (old) select @row_id_1 = POWER(2,28)*@siteid + isnull(@offsetvalue,1)
  select @row_id_1 = next value for dbo.seq_lr_head           
                                                                                                         
       INSERT INTO  [dbo].[TBL_LR_HEAD]                                                                                                    
                   (                                              
                  [row_id],                                                                       
                  [lr_id],                                                                                     
[creation_dt],                                                                                                    
                  [grand_total],                                           
                  [invoice_value],                                                                                                    
                  [invoice_no],                                                                                       
                  [lr_total_qty],                                                                      
                  [lr_total_weight],                                                                                          
      [reference_no],                                       
                  [edit_enabled],                                                                                                    
                  [lr_create2user],                                                                                      
                  [lr_coll_typ2coll_typ],                                                       
                  [lr_cor2bc_cust],                                  
                  [lr_con2bc_cust],                                                                                                    
                  [lr_billingparty2bc_cust],                                                                                        
                  [lr_to2branch],                                             
                  [lr_frm2branch],                                                                                                    
                  [lr_del_area2area],                                                                                  
                  [lr_colled_at2area],                                                                                                    
                  [lr_created_at2branch],                                                    
                  [lr_vehicle_type2app_elm],                                                                                                    
                  [lr_del_typ2app_elm],                                                                                                    
                  [lr_ops_status2app_elm],                                                                            
                  [lr_type2app_elm],                                                                                                    
                  [lr_current_br2site],                                                                                                    
                  [lr_payment_type2app_elm],                           
                  [lr_created_for2account],                                                                                                    
                  [lr_created2bus_dept],                                                                                     
                  [lr_coll_status2app_elm],                                                                             
                  [lr_franchise2bus_cust],                                                                                                    
                  [lr_coll_addr2adderss],                                                                                                    
     [lr_del_addr2address],                                                     
                  [lr_state2app_elm],                                                                  
                  [entry_date],                                                                                                    
                  [remarks],                                                                                                    
               [billing_station2branch],                                                                                  
  [stax_applicable_to2app_elm],                                                                                                    
                  [insurance_by2app_elm],                                      
                  [challan_no],                                                                 
                  [foc],                                
                  [esugamno],                                                                                                    
                  [insured_by2app_elm],                                                                                           
                  [is_cod],                                                                                                   
                  [lr_vehicle2vehicle],                                                                                                    
 [reporting_date],                                                                                                    
                  [lr_payable2app_elm],                                                           
                  [self],                                                                                                    
                  [cc_attach],                                                                               
                  [lr_gdn2branch],                                                                                
             [challan_date],                                     
                  [lr_cc_type2app_elm]        ,                                                                                            
                  lr_city2city ,                                                                                      
                  ser_tax,                                                                                      
                  lr_tocity  ,                                                                           
                  specail_instruction   ,                                                                        
                  innerqty         ,                                                                  
                  lr_reciptmode2app_elm ,                                                    
                  lr_transmode2app_elm ,                                            
                  quatation_no,                        
                  lr_delat_addres,              
                  is_freegc                                                                                
                  )                                                  
            VALUES                                                                                                    
                  ( @row_id_1,                                                   
                  @lr_id_2,                                                                                                    
                 @creation_dt_3,                                                                                                    
                  @grand_total_4,                                             
                  @invoice_value_7,                            
                  @invoice_no_8,                                                                                                    
                  @lr_total_qty_9,                                                              
                  @lr_total_weight_10,                                                                                                    
    @reference_no_11,                                                                                 
                  @edit_enabled_12,                                                                                  
         @lr_create2user_13,                                                         
                 268435458,                                                                                                    
                  @lr_cor2bc_cust_15,                                                                     
   @lr_con2bc_cust_16,                                                                                     
                  @lr_billingparty2bc_cust_17,                                                                                                   
                  @lr_to2branch_18,                                                                                                    
                  @lr_frm2branch_19,                                                                                                    
      @lr_del_area2area_20,                                                                   
                  @lr_colled_at2area_21,                                                                                                    
                  @lr_created_at2branch_22,                                                  
                  @lr_vehicle_type2app_elm_25,                                                                                                    
                  @lr_del_typ2app_elm_26,                                                                                                    
                  @lr_ops_status2app_elm_27,                                                                                                    
                  @lr_type2app_elm_28,                                                                                            
                  @lr_current_br2site_29,                                                                                                    
          @lr_payment_type2app_elm_30,                                                     
                  @lr_created_for2account_31,                                                                                        
                  @lr_created2bus_dept_34,                                                                                    
                  @lr_coll_status2app_elm_35,                                                                                                    
                  @lr_franchise2bus_cust_37,                                                                                                    
                  @lr_coll_addr2adderss_38,                                                                       
                  @lr_del_addr2address_39,                                                                                                    
                  @lr_state2app_elm_40,                                                                                                    
                  @entry_date_41,                                                                        
                  @remarks_42,                                                                                                    
                  @billing_station2branch_43,                                                                                      
                  @stax_applicable_to2app_elm_44,                                                                                                    
                  @insurance_by2app_elm_45,                                                                                                    
                  @challan_no_46,                                                                                                    
                  @foc_47,                                                                                                    
        @esugamno_48,                                                                                                    
            @insured_by2app_elm_49,                                                                                                    
  @is_cod_51,                                                                                                    
      @lr_vehicle2vehicle_53,                                                                                                    
                  @reporting_date_54,                                           
  @lr_payable2app_elm_55,                       
                  @self_57,                                                                                                    
    @cc_attach_58,                                                                                                    
                  @lr_gdn2branch_59,                                                                                                    
               @challan_date_60,                                                                                                    
                  @lr_cc_type2app_elm_61        ,                                                                      
                  @lr_city2city ,                                                                             
                  @ser_tax    ,                                                                
                  @lr_tocity  ,                                                                              
                  @spe_instruction     ,                                                                        
                  @inner_qty            ,                                                                  
                  @receipt_mode     ,                                              
                  @transport_mode  ,                                            
                  @quat_no ,                        
                   @lrdelat_type,              
                   @is_freegc                                                              
                  )                                                                      
                        Set @new_row_id = @row_id_1                                                                                            
                     --to generate WalkIn rowid                                                                                                    
                            declare @row_id_walkin as [int]                                                                                          
  set @offsetvalue =0                                                                                                    
                            select @offsetvalue =  offset from tbl_rowids  with (updlock) where tbl_id = 224                                                
                                                                                                                                                                         
                  update tbl_rowids  set offset = offset +1  where tbl_id = 224                                                                     
                            select @row_id_walkin = POWER(2,28)*@siteid + isnull(@offsetvalue,1)                                                                                                    
                                     --                                                            
                                                                                                                                                    
                       --Insert walkinparty                                              
                   IF @walkinconsignee<>'' OR @walkinconsignor<>''                                                                                                  
                 BEGIN                                                                                                  
                        INSERT INTO  [dbo].[TBL_WALKIN_PARTY]                                                                      
          (                                                                                        
   [row_id],                                                                                                    
         [entry_date],                                                                                                    
         [walkinconsignee],                                                                                                    
         [walkinconsignor],                                                                                                    
   [walkinparty2lr_head],               
         [_f_row_id],                                                                                                    
         [_f_obj_id],                                                                                                    
         [CreateDate]                                                                                                  
         )                                       
      VALUES                                          
         (                                                                                     
         @row_id_walkin,                                                                         
         getdate(),                                                                                                    
         @walkinconsignee,                                                                              
         @walkinconsignor,                                                                                                    
         @row_id_1,                                     
         @row_id_1,                             
         20,                                                                                                    
         getdate()                                                                                                  
         )                                                                                                   
                   END                                                                                                  
    END                                                                                      
    ELSE                                                                                                  
    BEGIN                                  
      --Lr Head Update                                                                     
      UPDATE [dbo].[TBL_LR_HEAD] SET                                                                                                  
      [lr_id]=@lr_id_2,                                                                                                  
    [creation_dt]=@creation_dt_3,                                                                                                  
      [grand_total]=@grand_total_4,                                                                                                  
      [invoice_value]=@invoice_value_7,                                             
      [invoice_no]=@invoice_no_8,                                                                                                  
      [lr_total_qty]=@lr_total_qty_9,                                               
      [lr_total_weight]=@lr_total_weight_10,                                                                                                  
      [reference_no]=@reference_no_11,                                                                                   
      [edit_enabled]=@edit_enabled_12,                                                                                                  
      [lr_create2user]=@lr_create2user_13,                                                         
               --   [lr_coll_typ2coll_typ]=@lr_coll_typ2coll_typ_14,                                                                                                    
                  [lr_cor2bc_cust]=@lr_cor2bc_cust_15,       
          [lr_con2bc_cust]=@lr_con2bc_cust_16,                                                                                                    
                  [lr_billingparty2bc_cust]=@lr_billingparty2bc_cust_17,                                                                                                    
                  [lr_to2branch]=@lr_to2branch_18,                                                                                    
--[lr_frm2branch]=@lr_frm2branch_19,      --arc 02052017            
                  [lr_del_area2area]=@lr_del_area2area_20,                                                                                          
                  [lr_colled_at2area]=@lr_colled_at2area_21,                                                                                                    
                  --[lr_created_at2branch]=@lr_created_at2branch_22,                                                                  
                  [lr_vehicle_type2app_elm]=@lr_vehicle_type2app_elm_25,                                                                                              [lr_del_typ2app_elm]=@lr_del_typ2app_elm_26,                                            
  
    
      
        
          
                                                        
                  [lr_ops_status2app_elm]=@lr_ops_status2app_elm_27,                                                                                                    
                  [lr_type2app_elm]=@lr_type2app_elm_28,                                                                                                    
                  --[lr_current_br2site]=@lr_current_br2site_29, --arc 02052017                                                                                                            
                  [lr_payment_type2app_elm]=@lr_payment_type2app_elm_30,                                                       
                [lr_created_for2account]=@lr_created_for2account_31,                                                                                                    
                  [lr_created2bus_dept]=@lr_created2bus_dept_34,                                                                                          
                  [lr_coll_status2app_elm]=@lr_coll_status2app_elm_35,                                                                                              
                  [lr_franchise2bus_cust]=@lr_franchise2bus_cust_37,                                                                                                    
  [lr_coll_addr2adderss]=@lr_coll_addr2adderss_38,                                                                                                 
                  [lr_del_addr2address]=@lr_del_addr2address_39,                                                                                      
                  [lr_state2app_elm]=@lr_state2app_elm_40,                                           
                  [entry_date]=@entry_date_41,                                                                                                    
                  [remarks]=@remarks_42,                                                                                                    
[billing_station2branch]=@billing_station2branch_43,                                                                                                    
                  [stax_applicable_to2app_elm]=@stax_applicable_to2app_elm_44,                                                                                                    
                  [insurance_by2app_elm]=@insurance_by2app_elm_45,                                                                                                    
                  [challan_no]=@challan_no_46,                                                                                                    
                  [foc]=@foc_47,                                                                                                    
            [esugamno]=@esugamno_48,                                                                    
                  [insured_by2app_elm]=@insured_by2app_elm_49,                                                                                                    
                  [is_cod]=@is_cod_51,                                                                  
    [lr_vehicle2vehicle]=@lr_vehicle2vehicle_53,                                                                                                    
                  [reporting_date]=@reporting_date_54,                                                                                                
                  [lr_payable2app_elm]=@lr_payable2app_elm_55,                                 
                  [self]=@self_57,                                                                                                    
                  [cc_attach]=@cc_attach_58,                                                                                                    
                  [lr_gdn2branch]=@lr_gdn2branch_59,                                                                                                    
                  [challan_date]=@challan_date_60,                                                   
          [lr_cc_type2app_elm]=@lr_cc_type2app_elm_61       ,                                                                                            
                  lr_city2city   =@lr_city2city                                                                                        
                   ,ser_tax =@ser_tax ,                                                                                      
                   lr_tocity=@lr_tocity   ,                                                                              
                   specail_instruction =@spe_instruction     ,                                                                        
                   innerqty =@inner_qty  ,                                                  
                  lr_reciptmode2app_elm=@receipt_mode,                                                    
                   lr_transmode2app_elm =@transport_mode    ,                                            
                   quatation_no = @quat_no         ,                                                       
                   lr_delat_addres = @lrdelat_type ,              
                   is_freegc=@is_freegc                             
                                                           
                  WHERE [row_id]=@lr_row_id                                                                                                  
                                                                                                                                      
                  set @row_id_1=@lr_row_id                     
                                      --          --Update walkinParty                                                     
                   IF @walkinconsignee<>'' OR @walkinconsignor<>''                                                                                                  
                   BEGIN                                                                                                  
                       UPDATE [dbo].[TBL_WALKIN_PARTY] SET                                                                   
        [walkinconsignee]=@walkinconsignee,                                                                                                  
        [walkinconsignor]=@walkinconsignor,                                                 
        [UpdateDate]=getdate()                                                                                                  
        WHERE [row_id]=@walkin_row_id                                                                                                  
                   END                   
                                                                                                                    
    END                                                                                                  
                                                                                                                         
                  --Lr Details                                                 
                                                                                                  
                  DECLARE @docHandle INT                               
                  -- Prepare XML document to insert in table variable                                                              
    EXEC sp_xml_preparedocument @docHandle OUTPUT, @Insert_LRdetails                                                                         
                                                                                                                   
                                                                                                                      
                  --Table variable with  rownumber_1 as identity seed field                                                                                                    
         DECLARE @TMP_LR_det AS TABLE                          (                                                                                                                             
         item_rate             [float],                                                                                                    
                        item_qty        [float],                                                                                                    
                        item_act_wt           [float],                                             
                        item_charged_wt       [float],                                                                                                    
                        invoice_no         [varchar](50),                                                                      
                        invoice_amt           [float],                                                                                                    
             distance              [float],                                                                                                    
                        item_length           [float],                                            
                        item_height [float],                                                              
                        item_width            [float],                                                                                                    
  lr_items2app_elm      [int],                                                                                                    
                        lr_pkg_type2app_elm   [int],                                                                      
                        lr_gen_units2app_elm  [int],                                                                            
                 lr_consgmt_charges    [int],                                                                                                    
                        cntr_coll_chrg        [int],                                                              
                        cntr_delv_chrg        [int],                                                                                                   
    cntr_godwn_chrg       [int] ,                                                                                                    
  lr_det_rowid          [int] ,                                                                                                    
  row_id_status         [varchar](10) ,                           
  item_desc [varchar](100),   
  eway_bill_no  [varchar](100),                     
                        rownumber  int identity(1,1) not null                                                                                                    
                       )                                                                                       
                                                                                                                  
 --inserted records from xml to Table variable                                                                                                                         
                      INSERT INTO @TMP_LR_det  SELECT              
                                                      [item_rate],                                                                 
    [item_qty],                                                                                                    
                    [item_act_wt],                                
                     [item_charged_wt],                                                                                                    
                                          [invoice_no],                                                                                                    
                                                      [invoice_amt],                                                                                                    
                          [distance],                                                                                                
   [item_length],                                       
                                               [item_height],                                                                                                    
                                                                              [item_width],                                                                                                    
                                                                                   [lr_items2app_elm],                                                                                         
                               [lr_pkg_type2app_elm],                                                                                                    
                                                                              [lr_gen_units2app_elm],                                                               
                                                      [lr_consgmt_charges],                                                                                                    
                                                      [cntr_coll_chrg],                                                                                               
               [cntr_delv_chrg],                                                                                          
                                                      [cntr_godwn_chrg],                                                                                                    
                                                      [lr_det_rowid],                                                                                                  
                                                      [row_id_status]   ,                          
                      [item_desc]  ,  
                [eway_bill_no]                                                                                             
                                                        
                         FROM OpenXml( @docHandle, '/root/LrDetail', 1)   WITH                                                                                                     
                                                 (                                                                                                  
                                                                             item_rate              [float],                                                                                                    
                                                  item_qty               [float],                                                                                                    
                                                     item_act_wt            [float],                                                                                                    
                                                     item_charged_wt        [float],                                                                                                    
                           invoice_no [varchar](50),                                                                                                    
                                                     invoice_amt     [float],                                                                                                    
                                      distance               [float],                                                                                                    
                                                                               item_length            [float],                                                        
                                                     item_height       [float],                   
                                                     item_width             [float],                                                                                                    
  lr_items2app_elm       [int],                                                                                                    
                                                     lr_pkg_type2app_elm    [int],                                                                                                    
                                                                               lr_gen_units2app_elm   [int],                                                                 
                                                     lr_consgmt_charges     [int],                                                                                                    
                                                     cntr_coll_chrg         [int],                                                                                
                     cntr_delv_chrg         [int],                                                                                                    
                                                                             cntr_godwn_chrg        [int],                                                                                                  
                                                                               lr_det_rowid           [int],                                                                                                    
     row_id_status          [varchar](10)    ,                          
                                                     item_desc      [varchar](100),eway_bill_no  [varchar](100)                                                                                   
                                 )                                        
                                                                          
                  EXEC sp_xml_removedocument @docHandle                                                                                                     
                                                                                                                    
                  DECLARE @ROWCOUNT INT, @i_ctr INT                                                                                                    
      SELECT @ROWCOUNT = COUNT(1) FROM @TMP_LR_det                                                                                                
         SET @i_ctr =1                            
       
         --loop through all rows                                                                                                  
      WHILE (@ROWCOUNT>=@i_ctr)                                                                                 
      BEGIN                                                                                                   
           IF  (select row_id_status from @TMP_LR_det where rownumber =@i_ctr)='2BAdded'                                                                                                  
                       BEGIN                                                               
               --to generate LRDetails rowid                                                                                                 
                            declare @row_id_LR_details    as [int]                                                                                                                        set @offsetvalue =0                                                 
  
    
      
        
                                                   
                                                  
                            -- LR detail row id from the shared sequence seq_lr_det (2026-10-27), the same source the Angular / Ionic
  -- ORM uses, so a legacy save and an app save can never take the same row_id. Replaced:
  -- (old) select @offsetvalue =  offset from tbl_rowids  with (updlock) where tbl_id = 25
  -- (old) update tbl_rowids  set offset = offset +1  where tbl_id = 25
  -- (old) select @row_id_LR_details = POWER(2,28)*@siteid + isnull(@offsetvalue,1)
  select @row_id_LR_details = next value for dbo.seq_lr_det                                                                                                    
 --to generate rowid                                                                                                    
                                                                               
                            --inserting into actual DB                                                                                                    
                                            INSERT INTO  [dbo].[TBL_LR_DETAILS]                                                                                    
                                                      ( [row_id],                                                                                                    
                                                    [item_rate],                                                              
                                            [item_qty],                                                                                     
                                                      [item_act_wt],                                                                      
                                                      [item_charged_wt],                                                                                                    
                                                      [invoice_no],                                                                               
                                                      [invoice_amt],                                                                                                    
                               [distance],                                                                                                    
                                           [item_length],                                                                                                    
                                                      [item_height],                                                                                                    
                                                      [item_width],                                                                                                    
                                                           [lr_details2lr_head],                                                                                                    
                                                                                [lr_items2app_elm],                                                                                                    
                                              [lr_pkg_type2app_elm],                                                                  
                                                                                [lr_gen_units2app_elm],                                                                                         
                                                      [lr_consgmt_charges],                                                                                                    
                                                      [cntr_coll_chrg],                                                                                                    
                                                      [cntr_delv_chrg],                                                                                                    
                                                      [cntr_godwn_chrg],                          
                                                      [item_desc],  
               eway_bill_no                          
                        )                                                                                                                                         
                                            VALUES                                                                                                    
                                 ( @row_id_LR_details,                                     
                                 ( select item_rate from @TMP_LR_det where rownumber =@i_ctr  ),                                                                                               
                                                        (select item_qty from @TMP_LR_det where rownumber =@i_ctr),                                                                                                    
                                                        (select item_act_wt from @TMP_LR_det where rownumber =@i_ctr),                                                                                                    
                                                                                    (select item_charged_wt from @TMP_LR_det where rownumber =@i_ctr),                                                                                                    
                                                  (select invoice_no from @TMP_LR_det where rownumber =@i_ctr),                                                                                                    
                                  (select invoice_amt from @TMP_LR_det where rownumber =@i_ctr),                                                                                             
                                                        (select distance from @TMP_LR_det where rownumber =@i_ctr),                                                                     
                                                        (select item_length from @TMP_LR_det where rownumber =@i_ctr),                                              
                                                        (select item_height from @TMP_LR_det where rownumber =@i_ctr),                                                                                                    
                        (select item_width from @TMP_LR_det where rownumber =@i_ctr),                                                                                                    
                                                                                     @row_id_1,          
                                                                                    (select lr_items2app_elm from @TMP_LR_det where rownumber =@i_ctr),                                                                                 
                                                                                (select lr_pkg_type2app_elm from @TMP_LR_det where rownumber =@i_ctr),                                                                             
                                                                                    (select lr_gen_units2app_elm from @TMP_LR_det where rownumber =@i_ctr),                                  
                                                (select lr_consgmt_charges from @TMP_LR_det where rownumber =@i_ctr),                                                                                                    
                                                        (select cntr_coll_chrg from @TMP_LR_det where rownumber =@i_ctr),                                                              
                                                        (select cntr_delv_chrg from @TMP_LR_det where rownumber =@i_ctr),                                                                                                    
                                                        (select cntr_godwn_chrg from @TMP_LR_det where rownumber =@i_ctr) ,                          
                                                        (select isnull(item_desc,'') as item_desc from @TMP_LR_det where rownumber =@i_ctr),  
              (select isnull(eway_bill_no,'') as eway_bill_no from @TMP_LR_det where rownumber =@i_ctr)                                                                                 
                                                      )   
  
  
   
                   insert into temp_lr_head_pk values (@row_id_1 ,@lr_id_2,@row_id_LR_details,@lr_cor2bc_cust_15 ,@lr_con2bc_cust_16 ,@lr_frm2branch_19 ,@lr_to2branch_18 ,                                                  
    
       
        
         
            
              
                
                  
                    
                      
                        
                          
                            
                              
                                
                                  
                                    
                                      
                                            
                                              
                                                                                                                              
                                                    (select lr_pkg_type2app_elm from @TMP_LR_det where rownumber =@i_ctr),  (select lr_items2app_elm from @TMP_LR_det where rownumber =@i_ctr),                                                             
                                                      (select item_act_wt from @TMP_LR_det where rownumber =@i_ctr),                                                              
              (select item_qty from @TMP_LR_det where rownumber =@i_ctr),                                                               
                                                                                          
      (select invoice_amt from @TMP_LR_det where rownumber =@i_ctr),                                                             
                                                          (select invoice_no from @TMP_LR_det where rownumber =@i_ctr),                                                              
                                                                              
                        getDate(),CONVERT (date,getdate()),         @lr_create2user_13    )                                                                  
                                                                                   
      
                       END                                                                        
                       ELSE IF  (select row_id_status from @TMP_LR_det where rownumber =@i_ctr)='2BUpdate'                                                                                                  
                       BEGIN                                                                                              
                            --Updating Lr details                                                                                                  
   UPDATE [dbo].[TBL_LR_DETAILS] SET                                                                                                  
               [item_rate]=(select item_rate from @TMP_LR_det where rownumber =@i_ctr),                                          
                    [item_qty]=(select item_qty from @TMP_LR_det where rownumber =@i_ctr),                                                                                                    
                                                      [item_act_wt]=(select item_act_wt from @TMP_LR_det where rownumber =@i_ctr),                                                                                                    
                                                      [item_charged_wt]=(select item_charged_wt from @TMP_LR_det where rownumber =@i_ctr),                                                                                 
                                                     [invoice_no]=(select invoice_no from @TMP_LR_det where rownumber =@i_ctr),                                                    
       [invoice_amt]=(select invoice_amt from @TMP_LR_det where rownumber =@i_ctr),                                                   
                                                      [distance]=(select distance from @TMP_LR_det where rownumber =@i_ctr),                                                                                                    
                                                      [item_length]=(select item_length from @TMP_LR_det where rownumber =@i_ctr),                                         
         [item_height]=(select item_height from @TMP_LR_det where rownumber =@i_ctr),                                                                                                    
                                                      [item_width]=(select item_width from @TMP_LR_det where rownumber =@i_ctr),                                                                                                   
                                                      [lr_items2app_elm]=(select lr_items2app_elm from @TMP_LR_det where rownumber =@i_ctr),                                                                                         
               [lr_pkg_type2app_elm]=(select lr_pkg_type2app_elm from @TMP_LR_det where rownumber =@i_ctr),                                                                                 
                        [lr_gen_units2app_elm]=(select lr_gen_units2app_elm from @TMP_LR_det where rownumber =@i_ctr),                                                                    
                                                      [lr_consgmt_charges]=(select lr_consgmt_charges from @TMP_LR_det where rownumber =@i_ctr),                                                      
                                                      [cntr_coll_chrg]=(select cntr_coll_chrg from @TMP_LR_det where rownumber =@i_ctr),                                                                                            
                                                      [cntr_delv_chrg]=(select cntr_delv_chrg from @TMP_LR_det where rownumber =@i_ctr),                                                         
                                                      [cntr_godwn_chrg]=(select cntr_godwn_chrg from @TMP_LR_det where rownumber =@i_ctr)  ,                          
                                                      [item_desc]=(select isnull(item_desc,'') as item_desc from @TMP_LR_det where rownumber =@i_ctr),  
                eway_bill_no=(select isnull(eway_bill_no,'') as eway_bill_no from @TMP_LR_det where rownumber =@i_ctr)   
                                                          
        WHERE  [row_id]=(select lr_det_rowid from @TMP_LR_det where rownumber =@i_ctr)      
   
set @String=(select isnull(eway_bill_no,'') as eway_bill_no from @TMP_LR_det where rownumber =@i_ctr)  
  
  
                                             
                                                                                        
       delete temp_lr_head_pk where lr_det_rowid =(select lr_det_rowid from @TMP_LR_det where rownumber =@i_ctr)                                                           
                                                
 insert into temp_lr_head_pk values (@row_id_1 ,@lr_id_2,(select lr_det_rowid from @TMP_LR_det where rownumber =@i_ctr) ,@lr_cor2bc_cust_15 ,@lr_con2bc_cust_16 ,@lr_frm2branch_19 ,@lr_to2branch_18 ,                                                        
   
    
     
        
           
           
              
                 
                  
                   
                      
                         
                          
                            
                             
                                 
                                 
                                                                                                                              
                                                    (select lr_pkg_type2app_elm from @TMP_LR_det where rownumber =@i_ctr),  (select lr_items2app_elm from @TMP_LR_det where rownumber =@i_ctr),                                                       
                                                      (select item_act_wt from @TMP_LR_det where rownumber =@i_ctr),                                                              
                                                      (select item_qty from @TMP_LR_det where rownumber =@i_ctr),                                                               
                                              
            (select invoice_amt from @TMP_LR_det where rownumber =@i_ctr),                                                             
                                                     (select invoice_no from @TMP_LR_det where rownumber =@i_ctr),                                                              
                                                                              
                        getDate(),CONVERT (date,getdate()),         @lr_create2user_13    )                                                                
             
            END                                                                                                  
                       ELSE IF (select row_id_status from @TMP_LR_det where rownumber =@i_ctr)='2BDelete'                                                                                                  
                     BEGIN                                                                               
                             --Deleting Lr Details       
                                           DELETE FROM [dbo].[TBL_LR_DETAILS] WHERE  [row_id]=(select lr_det_rowid from @TMP_LR_det where rownumber =@i_ctr)                                                                                                  
                     delete temp_lr_head_pk where lr_det_rowid =(select lr_det_rowid from @TMP_LR_det where rownumber =@i_ctr)   
      delete from tbl_lr_ewaybills  where  [lr_detail_id2lr_details]=(select lr_det_rowid from @TMP_LR_det where rownumber =@i_ctr)                                  
                                                                              
                       END                                                                                           
                       set @i_ctr = @i_ctr + 1                                                                                                    
      END                                                                               
                                                                                                                          
      -- For Lr Charges            
                  DECLARE @docHandleCharges INT                                                                                                  
                                                                                      
                 -- Prepare XML document to insert in table variable                                            
                  EXEC sp_xml_preparedocument @docHandleCharges OUTPUT, @Insert_Lrcharges                                                                                                    
                                                      
                  --Table variable with  rownumber_1 as identity seed field                                                                                                    
                  DECLARE @TMP_LR_charges AS TABLE                                          
                   (                                                                                               
                        amount     [float],                                                                                                    
                        billed_rowid            [int],                                                          
                        foc_row_id       [int],                                                  
                        foc_obj_id              [int],                                 
                        lr_chrg_hd2chrg_hd    [int],                                                                                                    
                        lr_chrg_bp2app_elm      [int],                                                                                                    
 lr_chrg_bp_owner2branch [int],                                                                                                             lr_chrg_challan2challen [int],                                                                                    
  
    
       
               
                        lr_chrg_row_id          [int] ,                                                                                                    
            row_id_status           [varchar](10) ,                                                                                                  
                        rownumber  int identity(1,1) not null                                                 
                       )                                                                
                                                
                     --inserted records from xml to Table variable                                                                       
                      INSERT INTO @TMP_LR_charges  SELECT                                                                                                       
                                    [amount],                                                                                                    
                                                      [billed_rowid],                                                                                                    
                                                      [foc_row_id],                                                                                                    
                                                      [foc_obj_id],                                                                                                    
                                                      [lr_chrg_hd2chrg_hd],                                                                               [lr_chrg_bp2app_elm],                                                                  
                                    
                                      
                                             
                                                      [lr_chrg_bp_owner2branch],                                                                                                    
                       [lr_chrg_challan2challen],                                                                                                  
                                                      [lr_chrg_row_id],                                                                                                  
                                                      [row_id_status]                                                                                                  
                                                                                                                                                         
                                                      FROM OpenXml( @docHandleCharges, '/root/LrCharges', 1)   WITH                              
                                                      (                                                    
                     amount                   [float],                                                                                                  
              billed_rowid             [int],                                                                                                    
                       foc_row_id               [int],                                                                                                    
                                      foc_obj_id               [int],                                                                                                    
                     lr_chrg_hd2chrg_hd       [int],                               
                                                      lr_chrg_bp2app_elm       [int],                                                                                                    
                                                      lr_chrg_bp_owner2branch  [int],                                                
                                                lr_chrg_challan2challen  [int],                                                                 
                                            lr_chrg_row_id           [int] ,                                                                                                    
                                                      row_id_status            [varchar](10)                                                                                                   
                                                      )                                                                                                   
                                                                                                                                  
                  EXEC sp_xml_removedocument @docHandleCharges                             
                  DECLARE @ROWCOUNT_chg INT, @i_ctr_chg INT                                                                                                    
      SELECT @ROWCOUNT_chg = COUNT(1) FROM @TMP_LR_charges                                                                                                    
      SET @i_ctr_chg =1                                              
                                                                                                        
      --loop through all rows                                                                                                    
      WHILE (@ROWCOUNT_chg>=@i_ctr_chg)                                                                                                    
                  BEGIN                                                                              
                       IF  (select row_id_status from @TMP_LR_charges where rownumber =@i_ctr_chg)='2BAdded'                                                                                                  
                       BEGIN                                                                    
               --to generate LRCharges rowid                                                                                     
                             declare @row_id_LR_charges    as [int]                                                                                                    
                             set @offsetvalue =0                                                                                                    
                             select @offsetvalue =  offset from tbl_rowids  with (updlock) where tbl_id = 21                                                                                                  
                                                                                                                               
                             update tbl_rowids  set offset = offset +1  where tbl_id = 21                             
              select @row_id_LR_charges = POWER(2,28)*@siteid + isnull(@offsetvalue,1)                                                                       
  --to generate rowid                                                                                                    
                                                                                                                               
                               --inserting into actual LrCharges                                                                                                    
               INSERT INTO  [dbo].[TBL_LR_CHARGES]                                                                                                    
( [row_id],                                                                         
                                                      [amount],                                                       
                                                      [billed_rowid],                                                                                                    
                 [foc_row_id],                                                                                                    
                                                      [foc_obj_id],                                                                                                    
                          [lr_chrg_hd2chrg_hd],                                                                                                    
                            [lr_chrg_item2lr_head],                                                                                                    
   [lr_chrg_bp2app_elm],                                                                          
                                                      [lr_chrg_bp_owner2branch],                                                
                                                      [lr_chrg_challan2challen])                                                         
                                            VALUES                                                                              (                                                                                                   
                                                        @row_id_LR_charges,                                                                                                   
                                  ( select amount from @TMP_LR_charges where rownumber =@i_ctr_chg ),                                                                                                    
                                                        (select billed_rowid from @TMP_LR_charges where rownumber =@i_ctr_chg),                                                                                                    
                                           (select foc_row_id from @TMP_LR_charges where rownumber =@i_ctr_chg),                                                      
                          (select foc_obj_id from @TMP_LR_charges where rownumber =@i_ctr_chg),                                               
                                                 (select lr_chrg_hd2chrg_hd from @TMP_LR_charges where rownumber =@i_ctr_chg),                                                                                    
                                                         @row_id_1,                                                                                                    
                                             (select lr_chrg_bp2app_elm from @TMP_LR_charges where rownumber =@i_ctr_chg),                                                                                                    
                   (select lr_chrg_bp_owner2branch from @TMP_LR_charges where rownumber =@i_ctr_chg),                                                                                                    
                            (select lr_chrg_challan2challen from @TMP_LR_charges where rownumber =@i_ctr_chg)                                                        
               )                                                                                                   
   END                                                                                                  
                       ELSE IF (select row_id_status from @TMP_LR_charges where rownumber =@i_ctr_chg)='2BUpdate'                                                                                                  
                       BEGIN                                                                                                  
                            --Updating Lr Charges                                                                                                  
                                            UPDATE [dbo].[TBL_LR_CHARGES] SET                                                                                                  
                    [amount]=(select amount from @TMP_LR_charges where rownumber =@i_ctr_chg),                            
                                                      [billed_rowid]=(select billed_rowid from @TMP_LR_charges where rownumber =@i_ctr_chg),                                                                                                    
                                     [foc_row_id]=(select foc_row_id from @TMP_LR_charges where rownumber =@i_ctr_chg),                                                                          
                                                      [foc_obj_id]=(select foc_obj_id from @TMP_LR_charges where rownumber =@i_ctr_chg),                                                                                                    
              [lr_chrg_hd2chrg_hd]=(select lr_chrg_hd2chrg_hd from @TMP_LR_charges where rownumber =@i_ctr_chg),                                                                                         
                                    [lr_chrg_bp2app_elm]=(select lr_chrg_bp2app_elm from @TMP_LR_charges where rownumber =@i_ctr_chg)--,                                                                                       
                                                      --[lr_chrg_bp_owner2branch]=(select lr_chrg_bp_owner2branch from @TMP_LR_charges where rownumber =@i_ctr_chg)                                                             
         WHERE [row_id]=(select lr_chrg_row_id from @TMP_LR_charges where rownumber =@i_ctr_chg)                                                                                                  
                       END                                                                                                  
            ELSE IF (select row_id_status from @TMP_LR_charges where rownumber =@i_ctr_chg)='2BDelete'                                                                                             
                       BEGIN                                                                                                  
                            --Deleting Lr Charges                                                                     
                                       DELETE FROM [dbo].[TBL_LR_CHARGES] WHERE [row_id]=(select lr_chrg_row_id from @TMP_LR_charges where rownumber =@i_ctr_chg)                                                                                             
  
    
     
                       END                                       
                       set @i_ctr_chg = @i_ctr_chg + 1                                                                                                   
      END                                                                                                  
                                                                                                                    
                  IF @mode='Insert'                                                                                                                BEGIN                                                                                                   
             IF @Stationary_Type='POSTPRINTED'                                                                                 
                    BEGIN                                                                   
                          update TBL_BRANCH_MAX_IDS set cur_id=cur_id+1,updatedate=getdate() where row_id=@branch_max_row_id_63                                                                                                  
                         END                                                                                                    
                                                                                                                          
                        update TBL_STATIONRY_DSTRBN set qty_used=qty_used+1,updatedate=getdate() where row_id=@stationary_row_id_62                                                                                                   
                  END                                                                                                  
                            
            SET @lr_id = @lr_id +','+@new_row_id                                                                                                  
                  PRINT @lr_id                                                                                                    
                  set   @returnErrorMessage =''                                                                                                   
                                                                                                  
  END TRY                                   
  BEGIN CATCH                                         PRINT ERROR_MESSAGE();                                                                                                    
      rollback transaction                                                                                                    
      DECLARE @ErrorMessage NVARCHAR(4000);                                                                          
   DECLARE @ErrorSeverity INT;                                      
   DECLARE @ErrorState INT;                                                   
   DECLARE @Errornumber1 INT;                                                    
   DECLARE @ErrorSP varchar(50),@Errorline int;                                                                           
   DECLARE @loguserid nvarchar(120);                                                                                                    
                                                                                                    
      SELECT                                                                                                     
        @ErrorMessage = ERROR_MESSAGE(),                                                                                                    
        @ErrorSeverity = ERROR_SEVERITY(),                                                                                                    
        @ErrorState = ERROR_STATE(),                                                      
   @Errornumber1 =  ERROR_NUMBER() ,                                                  
        @ErrorSP=ERROR_PROCEDURE(),                                                                                                    
        @Errorline=ERROR_LINE(),                                                                 
@loguserid=@lr_create2user_13                                                                                                    
                                                                                                      
      INSERT INTO TBL_ErrorMessage  select @Errornumber1,@ErrorSeverity,@ErrorState,@ErrorSP,@ErrorMessage,@Errorline,GETDATE(),@loguserid,'',@row_id_1,'Lrhead','GC'                                                              
                                                                                       
      SET @returnErrorMessage = @ErrorMessage                                                                                      
      PRINT @returnErrorMessage                                                                                                    
                                                                                                      
  END CATCH                                                                                                    
                                                                 
 IF @@TRANCOUNT > 0                                                                                                    
 COMMIT TRANSACTION;                                                       
  exec jwf_sp_lr_ewaybill_inser_update @row_id_1                                                                                                
END
go
set quoted_identifier on;
set ansi_nulls on;
go

