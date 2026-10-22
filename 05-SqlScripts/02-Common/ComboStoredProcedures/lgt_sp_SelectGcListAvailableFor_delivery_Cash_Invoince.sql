  GO
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectGcListAvailableFor_delivery_Cash_Invoince') and type = 'P')
begin
   drop procedure lgt_sp_SelectGcListAvailableFor_delivery_Cash_Invoince;
end

go        
  
            
     
                                                              
CREATE procedure [dbo].[lgt_sp_SelectGcListAvailableFor_delivery_Cash_Invoince]                              
(                                 
@nTopRows int=200,                                                                                
 @sUserSearchText varchar(30),                                                                                
 @sUmbrellaSearchText varchar(30),                                                                                
 @sExcludeRowIds varchar(2000),                                                                                
 @sLoginBranchRowId varchar(15),                                                                            
 @sCustRowId varchar(15)     =''                             
                                                                        
                                                                                 
)                                                                                 
as                               
                                                                    
             
              
if @sUserSearchText ='%' begin  set @nTopRows =10000 end            
SET NOCOUNT ON;                             
begin try                                              
                        
  declare                                        
  @nTopRows_Sniff int=@nTopRows,                                                                                
  @sUserSearchText_Sniff varchar(30)=@sUserSearchText,                                                                                
  @sUmbrellaSearchText_Sniff varchar(30)= @sUmbrellaSearchText,                                                                                
  @sExcludeRowIds_Sniff varchar(2000)=@sExcludeRowIds,                                                                                
  @sLoginBranchRowId_Sniff varchar(15)=@sLoginBranchRowId,                                                                            
  @sCustRowId_Sniff varchar(15)=@sCustRowId                                                          
                                            
   declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                                                                  
   declare @fromdate as datetime = '04/01/2018'                            
 
	 declare @LR_IrrespectiveOfDelType int ;
select @LR_IrrespectiveOfDelType=cast(a.def_value as int) from TBL_APP_CONFIG_VAR a where a.var_name='LR_IrrespectiveOfDelType';
set @LR_IrrespectiveOfDelType=isnull(@LR_IrrespectiveOfDelType,0)

declare @nGodawnDelivery int = dbo.rwf_fn_getAppListElmRowId('DELIVERY_TYPE','GODOWN_DELIVERY');
declare @nLocalDelivery int = dbo.rwf_fn_getAppListElmRowId('DELIVERY_TYPE','LOCAL_DELIVERY');


--ho branch logic start
DECLARE @isLoginHobranch BIT = 0;
DECLARE @HoBranchList VARCHAR(MAX);

-- Get the HO branch list from config
SELECT @HoBranchList = def_value
FROM tbl_app_config_var
WHERE var_name = 'Ho_Branch_row_id';

-- Check if @sLoginBranchRowId is inside the list
IF EXISTS (
    SELECT 1
    FROM STRING_SPLIT(@HoBranchList, ',')
    WHERE LTRIM(RTRIM(value)) = @sLoginBranchRowId
)
BEGIN
    SET @isLoginHobranch = 1;
END
ELSE
BEGIN
    SET @isLoginHobranch = 0;
END;
--ho branch logic end
 

--GST Calculation

declare @CgstRowId int,@IgstRowid int ,@SgstRowid int ,@Ugst int,@Tds int,@Deduction int;
select @CgstRowId=  row_id from TBL_CHRG_HEAD where chrg_code='@CGS';
select @IgstRowid= row_id from TBL_CHRG_HEAD where chrg_code='@IGS'
select @SgstRowid=row_id from TBL_CHRG_HEAD where chrg_code='@SGS'
select @Ugst= row_id from TBL_CHRG_HEAD where chrg_code='@UGS'
select @Tds = row_id from TBL_CHRG_HEAD where chrg_code='@TDS'
select @Deduction = row_id from TBL_CHRG_HEAD where chrg_code='@DED'

--
--
   declare @ControllingBrWiseLR  int                                                        
   select @ControllingBrWiseLR = def_value from tbl_app_config_var  with(nolock)   where var_name='ControllingBrWiseLR_inCS'                                                                          
                        
  declare @LoginBranchControlingbranch  varchar(15)                                                                   
 set @LoginBranchControlingbranch='';                              
 if @ControllingBrWiseLR ='1'                                                                  
  begin                                                             
    select @LoginBranchControlingbranch = rep_branch2branch from tbl_branch with(nolock)  where                             
    row_id = @sLoginBranchRowId_Sniff                                                                  
                                         
  end                                                                  
  else                                                                    
   begin                     
    set @LoginBranchControlingbranch ='1'                                                                  
   end                                                                  
              declare @LrPayType int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');  
                       
              
 declare @UNLOADED_Row_ID int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','UNLOADED');                  
 declare @CROSSING_ROW_ID int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CROSSING');            
 declare @RETURN_ROW_ID int = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','RETURN_T');            
             
 --SELECT * FROM TBL_BUS_CUST WHERE CUST_NAME ='RAJENDRA CLOTH STORES`'            
                      
  declare @lrrowid as table (lrrowid int)                            
  --delete from @lrrowid                             
 declare @cnt as int =isnull((select count(lrrowid) from @lrrowid),0)            
  if isnull(@cnt,0) >0 begin   delete from @lrrowid  end                         
                         
        
  if @ControllingBrWiseLR =0         
  begin                             
  --insert into @lrrowid                             
                      
 select  top (@nTopRows)    a.row_id as Code, a.lr_id as Text,                                                           
  cast(a.creation_dt as varchar(10)) as LrCreatedDate,                                   
  f.cust_name as LrConsignee,
   isnull(cgst.amount,0)       AS CGST,
    isnull(sgst.amount ,0)      AS SGST,
    isnull(igst.amount ,0)      AS IGST,
    isnull(ugst.amount ,0)      AS UGST,
    isnull(tds.amount ,0)       AS TDS,
    isnull(ded.amount ,0)       AS Deduction,
  a.grand_total as GCamount  
   ,isnull((select name from TBL_APP_LIST_ELM al  
   where al.row_id=a.lr_payment_type2app_elm),'') as LRPayMentText,    
   isnull(a.lr_total_qty,0) as LrQty from tbl_lr_head a with (nolock)         
  inner join tbl_bus_cust f  with(nolock) on A.lr_con2bc_cust = f.row_id    
 OUTER APPLY (
    SELECT TOP 1 amount FROM tbl_lr_charges WITH (NOLOCK)
    WHERE lr_chrg_item2lr_head = a.row_id AND lr_chrg_hd2chrg_hd = @CgstRowId
) cgst

OUTER APPLY (
    SELECT TOP 1 amount FROM tbl_lr_charges WITH (NOLOCK)
    WHERE lr_chrg_item2lr_head = a.row_id AND lr_chrg_hd2chrg_hd = @SgstRowid
) sgst

OUTER APPLY (
    SELECT TOP 1 amount FROM tbl_lr_charges WITH (NOLOCK)
    WHERE lr_chrg_item2lr_head = a.row_id AND lr_chrg_hd2chrg_hd = @IgstRowid
) igst

OUTER APPLY (
    SELECT TOP 1 amount FROM tbl_lr_charges WITH (NOLOCK)
    WHERE lr_chrg_item2lr_head = a.row_id AND lr_chrg_hd2chrg_hd = @Ugst
) ugst

OUTER APPLY (
    SELECT TOP 1 amount FROM tbl_lr_charges WITH (NOLOCK)
    WHERE lr_chrg_item2lr_head = a.row_id AND lr_chrg_hd2chrg_hd = @Tds
) tds

OUTER APPLY (
    SELECT TOP 1 amount FROM tbl_lr_charges WITH (NOLOCK)
    WHERE lr_chrg_item2lr_head = a.row_id AND lr_chrg_hd2chrg_hd = @Deduction
) ded

  where                            
  (a.lr_ops_status2app_elm IN (@UNLOADED_Row_ID,@RETURN_ROW_ID,@CROSSING_ROW_ID)   
  or (a.ToPayPaymentStatus2App_Elm  is null 
  ))
        
  AND (
    (@LR_IrrespectiveOfDelType = 1 AND (--a.lr_del_typ2app_elm = @nLocalDelivery or
	a.lr_del_typ2app_elm=@nGodawnDelivery))
    OR @LR_IrrespectiveOfDelType <> 1
)
  and   1 = case                  
  when @sUserSearchText = '%' then 1                  
  when a.lr_id like @sUserSearchText then 1                  
  else 0                  
  end      and a.lr_to2branch = a.lr_current_br2site                            
  and convert (Date,a.creation_dt)>=@fromdate                            
  and a.lr_current_br2site = @sLoginBranchRowId        
        
                                 
                            
 end              
                            
 ELSE                            
 BEGIN                                        
  select  top (@nTopRows)    a.row_id as Code, a.lr_id as Text,                                                           
  cast(a.creation_dt as varchar(10)) as LrCreatedDate,                  
  f.cust_name as LrConsignee,
     isnull(cgst.amount,0)       AS CGST,
    isnull(sgst.amount ,0)      AS SGST,
    isnull(igst.amount ,0)      AS IGST,
    isnull(ugst.amount ,0)      AS UGST,
    isnull(tds.amount ,0)       AS TDS,
    isnull(ded.amount ,0)       AS Deduction,
  a.grand_total as GCamount
  , isnull((select name from TBL_APP_LIST_ELM al  
   where al.row_id=a.lr_payment_type2app_elm),'') as LRPayMentText,    
   isnull(a.lr_total_qty,0) as LrQty 
   from tbl_lr_head A with (nolock)                            
  inner join  tbl_branch d  with(nolock) on d.row_id = A.lr_to2branch                            
  inner join tbl_branch CB  with(nolock)on lr_current_br2site=CB.row_id               
               
  inner join tbl_bus_cust f  with(nolock) on A.lr_con2bc_cust = f.row_id 
OUTER APPLY (
    SELECT TOP 1 amount FROM tbl_lr_charges WITH (NOLOCK)
    WHERE lr_chrg_item2lr_head = a.row_id AND lr_chrg_hd2chrg_hd = @CgstRowId
) cgst

OUTER APPLY (
    SELECT TOP 1 amount FROM tbl_lr_charges WITH (NOLOCK)
    WHERE lr_chrg_item2lr_head = a.row_id AND lr_chrg_hd2chrg_hd = @SgstRowid
) sgst

OUTER APPLY (
    SELECT TOP 1 amount FROM tbl_lr_charges WITH (NOLOCK)
    WHERE lr_chrg_item2lr_head = a.row_id AND lr_chrg_hd2chrg_hd = @IgstRowid
) igst

OUTER APPLY (
    SELECT TOP 1 amount FROM tbl_lr_charges WITH (NOLOCK)
    WHERE lr_chrg_item2lr_head = a.row_id AND lr_chrg_hd2chrg_hd = @Ugst
) ugst

OUTER APPLY (
    SELECT TOP 1 amount FROM tbl_lr_charges WITH (NOLOCK)
    WHERE lr_chrg_item2lr_head = a.row_id AND lr_chrg_hd2chrg_hd = @Tds
) tds

OUTER APPLY (
    SELECT TOP 1 amount FROM tbl_lr_charges WITH (NOLOCK)
    WHERE lr_chrg_item2lr_head = a.row_id AND lr_chrg_hd2chrg_hd = @Deduction
) ded
  where
                             
  (A.lr_ops_status2app_elm IN (@UNLOADED_Row_ID,@RETURN_ROW_ID,@CROSSING_ROW_ID) 
    or (a.ToPayPaymentStatus2App_Elm  is null 
	))
     
     AND (
   ( @LR_IrrespectiveOfDelType = 1 AND (--a.lr_del_typ2app_elm = @nLocalDelivery or
   a.lr_del_typ2app_elm=@nGodawnDelivery))
    OR @LR_IrrespectiveOfDelType <> 1
)
  and   1 = case                  
  when @sUserSearchText = '%' then 1        
   
  when     A.lr_id like @sUserSearchText then 1                  
  else 0                  
  end                   
  and d.rep_branch2branch=CB.rep_branch2branch                            
                           
    AND (@isLoginHobranch = 1 OR CB.rep_branch2branch = @LoginBranchControlingbranch);

                                 
        
 END                              
              
 SET NOCOUNT off;                                                                              
 goto Normal_Exit;                                                    
                                                    
 Custom_Error_Exit:                                
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                                                    
                                                    
 Normal_Exit:                                                    
                                                    
 end try                                                        
 begin catch                                                         
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                                                    
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                                                    
 end catch; 
 go
