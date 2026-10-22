     
               
          GO
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectGcListAvailableFor_delivery') and type = 'P')
begin
   drop procedure lgt_sp_SelectGcListAvailableFor_delivery;
end

go        
  
     
              
                                                                   
create procedure [dbo].[lgt_sp_SelectGcListAvailableFor_delivery]                                      
(                                         
@nTopRows int=200,                                                                                        
 @sUserSearchText varchar(30),                                                                                        
 @sUmbrellaSearchText varchar(30),                                                                                        
 @sExcludeRowIds varchar(2000),                                                                                        
 @sLoginBranchRowId varchar(15),                                                                                    
 @sCustRowId varchar(15)     =''        
 --,@sSearchRoute int = -1    
     ,@sSearchRoute varchar(max) = '-1'                                                                             
                                                                                         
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
                               
  declare @aSearchRoutes table (   route_id int primary key  );   insert into @aSearchRoutes(route_id)  select distinct try_cast(val as int)  from dbo.fn_String_To_Table(@sSearchRoute, ',', 1) 
  where try_cast(val as int) is not null  and try_cast(val as int) > 0;        
  
   declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                                                                          
   declare @fromdate as datetime = '04/01/2018'                                    
                                                                               
     --        
  declare @LR_IrrespectiveOfDelType int ; select @LR_IrrespectiveOfDelType=cast(a.def_value as int) from TBL_APP_CONFIG_VAR a where a.var_name='LR_IrrespectiveOfDelType';       
  set @LR_IrrespectiveOfDelType=isnull(@LR_IrrespectiveOfDelType,0)       
         
  declare @Lr_Delivery_Type_all int ;     
  select @Lr_Delivery_Type_all=cast(a.def_value as int) from TBL_APP_CONFIG_VAR a where a.var_name='Lr_Delivery_Type_all';     
  set @Lr_Delivery_Type_all=isnull(@Lr_Delivery_Type_all,0)       
  --   declare @nGodawnDelivery int = dbo.rwf_fn_getAppListElmRowId('DELIVERY_TYPE','GODOWN_DELIVERY');        
--select @nGodawnDelivery        
declare @nLocalDelivery int = dbo.rwf_fn_getAppListElmRowId('DELIVERY_TYPE','LOCAL_DELIVERY');        
--select @nLocalDelivery        
--268435460        
--select lr_del_typ2app_elm,* from tbl_lr_head where lr_id='2501500047'        
         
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
      --select @ControllingBrWiseLR                           
  declare @LoginBranchControlingbranch  varchar(15)                                                                           
 set @LoginBranchControlingbranch='';                                      
 if @ControllingBrWiseLR ='1'                                                                          
  begin                                                                     
    select @LoginBranchControlingbranch = rep_branch2branch from tbl_branch with(nolock)  where                                     
    row_id = @sLoginBranchRowId_Sniff                                                                          
                                                 
  end                                                                          
  else    --@ControllingBrWiseLR ='0'                                                                         
   begin                             
    set @LoginBranchControlingbranch ='1'                                                                          
   end                                                                          
                                         
       --select * from tbl_app_list_elm where  list_elm2app_list = 805306569                
       --select * from tbl_app_list where row_id= 805306569                
 declare @UNLOADED_Row_ID int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','UNLOADED');                          
 declare @CROSSING_ROW_ID int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CROSSING');                    
 declare @RETURN_ROW_ID int = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','RETURN_T');                    
    declare @nReturned int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RETURNED');      
    declare @LrPayType int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');      
                    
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
  f.route_name as LrConsignee_Route,        
   isnull(cgst.amount,0)       AS CGST,        
    isnull(sgst.amount ,0)      AS SGST,        
    isnull(igst.amount ,0)      AS IGST,        
    isnull(ugst.amount ,0)      AS UGST,        
    isnull(tds.amount ,0)       AS TDS,        
    isnull(ded.amount ,0)       AS Deduction,        
  a.grand_total as GCamount ,           
      isnull((select name from TBL_APP_LIST_ELM al      
   where al.row_id=a.lr_payment_type2app_elm),'') as LRPayMentText,        
   isnull(a.lr_total_qty,0) as LrQty      
                             
 from tbl_lr_head a with (nolock)                 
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
        
  where --lr.lr_ops_status2app_elm not in (@DELIVERED_Row_ID,@CANCELLED_Row_ID,@DELIVERY_PLANNED_Row_ID)                                    
  (a.lr_ops_status2app_elm IN (@UNLOADED_Row_ID,@RETURN_ROW_ID,@CROSSING_ROW_ID,@nReturned)      
 --or (a.ToPayPaymentStatus2App_Elm  is null and lr_payment_type2app_elm=@LrPayType)    
  )              
  --and lr_total_weight < @GC_WEIGHT_FOR_TEMPOSHEET              
--  AND ( --    (@LR_IrrespectiveOfDelType = 1 AND a.lr_del_typ2app_elm = @nLocalDelivery) --    OR @LR_IrrespectiveOfDelType <> 1 --)        
AND (        
    @Lr_Delivery_Type_all = 1        
    OR (        
        @Lr_Delivery_Type_all = 0        
        AND (        
            @LR_IrrespectiveOfDelType <> 1        
            OR a.lr_del_typ2app_elm = @nLocalDelivery        
        )        
    )        
)        
        
  and   1 = case                          
  when @sUserSearchText = '%' then 1                          
  when a.lr_id like @sUserSearchText then 1                          
  else 0                          
  end        
  and a.lr_to2branch = a.lr_current_br2site                                    
  and convert (Date,a.creation_dt)>=@fromdate                                    
  and a.lr_current_br2site = @sLoginBranchRowId                
         
  --and (@sSearchRoute = -1 or  f.party2local_route = @sSearchRoute or f.party2local_route is null)    
       AND (not exists(select 1 from @aSearchRoutes) OR f.party2local_route in (select route_id from @aSearchRoutes) OR f.party2local_route IS NULL )       
  --and  a.lr_con2bc_cust = case  when (@sCustRowId_Sniff <>'') then @sCustRowId_Sniff  end                                       
                       
   --and 1= case  when @LR_IrrespectiveOfDelType='1'  then 1                                                     
   --    when @LR_IrrespectiveOfDelType='0' and lr.lr_del_typ2app_elm <> @GODOWNDELIVERY then 1                                                    
   --  else 0                                                      
   --  end                         
                                    
 end                      
                                    
 ELSE                                    
 BEGIN                                                
  select  top (@nTopRows)    a.row_id as Code, a.lr_id as Text,                                                                   
  cast(a.creation_dt as varchar(10)) as LrCreatedDate,                        
  f.cust_name as LrConsignee,        
  f.route_name as LrConsignee_Route,        
     isnull(cgst.amount,0)       AS CGST,        
    isnull(sgst.amount ,0)      AS SGST,        
    isnull(igst.amount ,0)      AS IGST,        
    isnull(ugst.amount ,0)      AS UGST,        
    isnull(tds.amount ,0)       AS TDS,        
    isnull(ded.amount ,0)       AS Deduction,        
  a.grand_total as GCamount,           
      isnull((select name from TBL_APP_LIST_ELM al      
   where al.row_id=a.lr_payment_type2app_elm),'') as LRPayMentText,        
   isnull(a.lr_total_qty,0) as LrQty  from tbl_lr_head A with (nolock)                      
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
  --A.lr_ops_status2app_elm IN (@UNLOADED_Row_ID,@RETURN_ROW_ID,@CROSSING_ROW_ID,@nReturned)     
  (a.lr_ops_status2app_elm IN (@UNLOADED_Row_ID,@RETURN_ROW_ID,@CROSSING_ROW_ID,@nReturned)     
  --or (a.ToPayPaymentStatus2App_Elm  is null and lr_payment_type2app_elm=@LrPayType)     
  )              
    
 AND (        
    @Lr_Delivery_Type_all = 1        
    OR (        
        @Lr_Delivery_Type_all = 0        
        AND (        
            @LR_IrrespectiveOfDelType <> 1        
            OR a.lr_del_typ2app_elm = @nLocalDelivery        
        )        
    )        
)        
        
  and   1 = case                          
  when @sUserSearchText = '%' then 1                
  --when   len(@sUserSearchText) >=7 and A.lr_id = @sUserSearchText then 1            
  when     A.lr_id like @sUserSearchText then 1                          
  else 0                          
  end                           
  and d.rep_branch2branch=CB.rep_branch2branch                                    
  and CB.rep_branch2branch = @LoginBranchControlingbranch--lr should not accpet in other controlling branch                                    
  -- and   (@sSearchRoute = '' or @sSearchRoute = '%' or f.route_name like '%' + @sSearchRoute + '%')     
 -- and (@sSearchRoute = -1 or  f.party2local_route = @sSearchRoute or f.party2local_route is null)    
      AND (not exists(select 1 from @aSearchRoutes) OR f.party2local_route in (select route_id from @aSearchRoutes) OR f.party2local_route IS NULL)   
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