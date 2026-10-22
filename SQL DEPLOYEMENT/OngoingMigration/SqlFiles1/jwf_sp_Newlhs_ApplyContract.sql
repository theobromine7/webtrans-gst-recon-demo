  
create PROCEDURE [dbo].[jwf_sp_Newlhs_ApplyContract] --268436041                        
@nLHSRowId int--,                        
as                         
Begin                        
 Begin -- Declaration section----------------                        
   declare  @nContractType int = 268435574,@dDocdate date, @nSaleContractType int = 268435573,@nFromBranch int, @nGrandTotal int = 0;                      
      declare @isCityContract int =0;                 
      declare @LrCount int =0;            
                  
   declare @sContractId varchar(50), @nRowId int, @nRate float, @nFreight float, @nDistance float                      
     ,@nFSC float, @nUnionCharges float, @nExpressCharges float,@nVendorRowId int, @nstopoverCharges float,@nDetentionCharges float,                       
     @nRouteDeviationCharges float,@nEmptyRunCharges float,@nFreightLr int;                        
                       
    DECLARE @LhsContracts TABLE                      
   (                      
     Contract_id varchar(50), Distance float, Freight float, stop_over_charges float, union_charges float, Express_charges float                      
     ,LrRowId int ,DetentionCharges float, RouteDeviationCharges float,EmptyRunCharges float                      
   )                      
                       
   --master data                        
   declare  @nBusinessProcess int = 268435635;                        
   declare  @nEmptyRunRowId int = (select row_id from TBL_APP_LIST_ELM with(nolock) where list_elm2app_list=268435461 and elm_ref='EMPTY_RUN' );                        
   declare  @nLhsEmptyRunRowId int = (select row_id from TBL_APP_LIST_ELM with(nolock) where list_elm2app_list=268435466 and elm_ref='EMPTY_RUN' );                        
                        
 END                      
                    
 Begin -- Fetch contract---------------------           
    --LHS INFO                      
  -- select @dDocdate = create_dt, @nVendorRowId = lhs_veh_vendor2bus_cust ,@LrCount=count(1)          
  -- from TBL_LHS_HEAD lh join  TBL_LHS_DET ld                       
  --on lh.row_id=ld.lhs_det2lhs_head                          
  --where   ld.lhs_det2lhs_head=@nLHSRowId            
          
    select @dDocdate = createdDate, @nVendorRowId = lhs_veh_vendor2bus_cust ,@LrCount=count(1)          
   from TBL_LHS_HEAD lh with(nolock) join  TBL_LHS_DET ld with(nolock)  on lh.row_id=ld.lhs_det2lhs_head     
    where   ld.lhs_det2lhs_head=@nLHSRowId           
   and row_id2lr_head <> 0          
  group by createdDate,lhs_veh_vendor2bus_cust          
           
          
  select @isCityContract  =case when  @dDocdate < '2023-04-01'   then   1 else 0 end            
   -- select @dDocdate Docdate, @nVendorRowId  VendorRowId,@LrCount LrCount,@isCityContract   isCityContract            
           
   --Fetch FSC rate                       
   select @nFSC = fscharges from tbl_fsc with(nolock) where [month]=datename(month,@dDocdate) and [year]= year(@dDocDate)                      
                      
                     
  --Fetch LHS contract rate  ----------------------------------------------------------                      
                  
  insert into @LhsContracts select top 1 Contract_id,  a.distance as distance ,case   when lhs.lhs_status2app_elm !=@nLhsEmptyRunRowId  then  (isnull(freight,0) * 1) else 0 end   as Freight,                      
    isnull( stop_over_charges,0) as  stop_over_charges                      
    ,isnull(union_charges,0) as union_charges, case when isnull(lhs.is_express_trans,0) =1 then isnull(Express_charges,0) else 0 end as Express_charges                      
    ,b.row_id as LrRowId,isnull(detention,0) as DetentionCharges ,isnull(route_deviation_charges,0) AS  RouteDeviationCharges                      
     ,case   when lhs.lhs_status2app_elm=@nLhsEmptyRunRowId  then  isnull(empty_run_charges,0) else 0 end as EmptyRunCharges                      
  from (select  lh.createdDate ,ld.row_id2lr_head lr_row_id ,lhs_city2city to_city,lhs_frm2city from_city                
  ,case when isnull(lh.is_express_trans,'0')='0' or isnull(lh.is_express_trans,'0')='FALSE' then 0 else 1 end as is_express_trans         
  ,lh.lhs_status2app_elm                      
  ,lhs_veh_vendor2bus_cust,lhs_veh_type2vehicle_type,ServiceType2App_List_Elm,Tarrif_Type2App_List_Elm,Billing_Type2App_List_Elm                
  from TBL_LHS_HEAD lh with(nolock) join  TBL_LHS_DET ld  with(nolock)                    
  on lh.row_id=ld.lhs_det2lhs_head                          
  where   ld.lhs_det2lhs_head=@nLHSRowId) lhs                      
                     
  join  tbl_lr_head b with(nolock)   on lhs.lr_row_id=b.row_id                      
  join tbl_contract_head a with(nolock)  on                      
   a.inactive=0 and a.contract_type2app_list_elm = @nContractType                 
   and lhs.createdDate  between a.start_date and a.end_date                         
   and a.movement_type2app_list_elm = b.movement_type2app_elm                 
  and a.transport_mode2app_list_elm =   b.lr_transmode2app_elm                     
  and a.customer2bus_cust = lhs.lhs_veh_vendor2bus_cust                       
  and a.vehicle_type2vehicle_type = lhs.lhs_veh_type2vehicle_type                 
  and a.service_type2app_list_elm = lhs.ServiceType2App_List_Elm                         
  and a.tariff_type2app_list_elm = lhs.Tarrif_Type2App_List_Elm                 
  and a.billing_type2app_list_elm = lhs.Billing_Type2App_List_Elm                         
and ((@isCityContract=1 and lhs.to_city=a.to_city2city  and lhs.from_city =a.frm_city2city )           
or (@LrCount=1 and @isCityContract=0 and b.lr_con2bc_cust=a.consignee2bust_cust and b.lr_cor2bc_cust=a.consignor2bust_cust ))                    
              
        
       
  --select * from  @LhsContracts                      
  --Calculate rates                      
  select @nFreight = max(freight), @nUnionCharges = SUM (union_charges),@nExpressCharges= sum(Express_charges),@nDetentionCharges=SUM(DetentionCharges),  
  @nRouteDeviationCharges=SUM(RouteDeviationCharges),@nEmptyRunCharges=SUM(EmptyRunCharges) from @LhsContracts                      
  select @nFreightLr = LrRowId  from @LhsContracts where Freight = @nFreight                      
  select @nstopoverCharges = sum(isnull(stop_over_charges,0)) from @LhsContracts where LrRowId != @nFreightLr                      
                           
 END                      
                 
--  select * from @LhsContracts                      
 --select @nLHSRowId, @nFreightLr, @nFreight nFreight,@nUnionCharges nUnionCharges,@nExpressCharges nExpressCharges,@nstopoverCharges nstopoverCharges,@nDetentionCharges nDetentionCharges,@nRouteDeviationCharges nRouteDeviationCharges,@nEmptyRunCharges  n
EmptyRunCharges, @nBusinessProcess, @nFromBranch,@nVendorRowId                      
 if ( (select count(1) from @LhsContracts) > 0)                      
 Begin           
 --Update LHS Charges-------------------                       
 update lh set lh.contract_id=(select top 1 Contract_id from @LhsContracts) from TBL_LHS_HEAD lh with(nolock)  where   lh.row_id=@nLHSRowId             
                 
  --1 Freight--                      
  exec jwf_sp_Newlhs_UpdateCharges @nLHSRowId, '@FRT', @nBusinessProcess, @nFreight, @nFromBranch,@nVendorRowId                      
                      
  --2 express charges                      
  exec jwf_sp_Newlhs_UpdateCharges @nLHSRowId, '@EXP', @nBusinessProcess, @nExpressCharges, @nFromBranch, @nVendorRowId                      
                      
  -- 8 Empty Return Charges                      
  exec jwf_sp_Newlhs_UpdateCharges @nLHSRowId, '@ERC', @nBusinessProcess, @nEmptyRunCharges, @nFromBranch, @nVendorRowId                      
                      
                 
 Begin --Update LR Charges--------------------                       
  DECLARE @nLrRowId int;                      
                       
  DECLARE cursor_lr CURSOR                      
  FOR SELECT                       
    lrrowid                      
   FROM                       
    @LhsContracts;                      
                       
  OPEN cursor_lr;                      
                       
  FETCH NEXT FROM cursor_lr INTO                       
   @nLrRowId;                      
  WHILE @@FETCH_STATUS = 0                      
   BEGIN                      
    PRINT @nLrRowId ;                      
    exec jwf_sp_lr_ApplyContract @nLrRowId,@nFreightLr;                      
        
    FETCH NEXT FROM cursor_lr INTO                       
     @nLrRowId;                      
   END;                      
                       
  CLOSE cursor_lr;                      
  DEALLOCATE cursor_lr;                      
 END                      
END                      
                      
else                       
                      
begin                       
                     
                      
 Begin --Update LHS Charges--------------------                       
  DECLARE @sChargCode varchar(20),@dChargAmount float,@nOpsStatus int,@nIsExpress int;             
                       
  DECLARE cursor_lhslr CURSOR                      
  FOR SELECT ch.chrg_code,rc.amount,lrh.transporter2bus_cust,lhsh.lhs_status2app_elm            
  ,case when isnull(lhsh.is_express_trans,'FALSE')='FALSE' or isnull(lhsh.is_express_trans,'FALSE')='0'  then 0 else 1 end as is_express_trans             
                      
     from tbl_lhs_head lhsh with(nolock) join tbl_lhs_det lhsd with(nolock) on lhsh.row_id=lhsd.lhs_det2lhs_head            
  join TBL_LR_HEAD lrh with(nolock) on lrh.row_id=lhsd.row_id2lr_head                               
  join TBL_INDENT_HEAD indh with(nolock) on indh.row_id=lrh.indentid2Indent_Head                       
                      
 join  [dbo].[TBL_RFQ_HEAD]  rh with(nolock)                       
 on rh.row_id2indent_head=lrh.indentid2Indent_Head                       
 join [dbo].[TBL_RFQ_ENTRY] re with(nolock) on rh.row_id =re.row_id2rfq_head and re.row_id2bus_cust=lhsh.lhs_veh_vendor2bus_cust                      
--and rh.rfq_round=re.round and re.row_id2bus_cust=lrh.transporter2bus_cust                      
join [dbo].[TBL_RFQ_CHARGES] rc with(nolock) on rh.row_id =rc.row_id2rfq_head and re.row_id2bus_cust=rc.row_id2bus_cust            
and rc.row_id2rfq_entry=re.row_id                    
join TBL_CHRG_HEAD ch on ch.row_id=rc.row_id2chrg_head                      
 where re.approve_status=1 and rc.amount > 0                      
 and lhsh.row_id=@nLHSRowId and lhsh.ServiceType2App_List_Elm=(select row_id from TBL_APP_LIST_ELM with(nolock) where  list_elm2app_list=268435475 and elm_ref='ADHOC')                      
 and ch.chrg_code in ('@FRT','@CHR','@EXP','@ERC')                      
  OPEN cursor_lhslr;                      
                       
  FETCH NEXT FROM cursor_lhslr INTO                       
   @sChargCode,@dChargAmount,@nVendorRowId,@nOpsStatus,@nIsExpress;                      
  WHILE @@FETCH_STATUS = 0                      
   BEGIN                  
   print @nIsExpress            
    print 'cursor_lhslr'                  
   if((@nOpsStatus != @nLhsEmptyRunRowId) and (@sChargCode='@FRT' or @sChargCode='@CHR'))                      
   begin                      
     exec jwf_sp_Newlhs_UpdateCharges @nLHSRowId, @sChargCode, @nBusinessProcess, @dChargAmount, @nFromBranch, @nVendorRowId                      
     end                      
     else if(@sChargCode='@EXP' and 1 = @nIsExpress)--express                      
     begin                      
      exec jwf_sp_Newlhs_UpdateCharges @nLHSRowId, @sChargCode, @nBusinessProcess, @dChargAmount, @nFromBranch, @nVendorRowId                      
                            
     end                      
     else if(@sChargCode='@ERC' ) --empty run                      
     begin                      
     if (@nOpsStatus = @nLhsEmptyRunRowId)                      
     begin                       
      exec jwf_sp_Newlhs_UpdateCharges @nLHSRowId, @sChargCode, @nBusinessProcess, @dChargAmount, @nFromBranch, @nVendorRowId                      
      end                      
     end                      
                      
    select @nLHSRowId, @sChargCode, @nBusinessProcess, @dChargAmount, @nFromBranch, @nVendorRowId,@nOpsStatus,@nIsExpress                      
                      
    FETCH NEXT FROM cursor_lhslr INTO     
     @sChargCode,@dChargAmount,@nVendorRowId,@nOpsStatus,@nIsExpress;                      
   END;                      
                       
  CLOSE cursor_lhslr;                      
  DEALLOCATE cursor_lhslr;                      
 END                      
                      
end                      
                   
                   
 update lch set lch.amount=                  
((select sum(lch.amount) from tbl_lhs_charges lch with(nolock) join tbl_chrg_head ch with(nolock) on lch.lhs_chrg_hd2chrg_hd=ch.row_id                  
    where lhs_chrg_det2lhs_head =@nLHSRowId and ch.chrg_code not in ('@ADV','@BAL'))                  
-(select sum(lch.amount) from tbl_lhs_charges lch with(nolock) join tbl_chrg_head ch with(nolock) on lch.lhs_chrg_hd2chrg_hd=ch.row_id                  
    where lhs_chrg_det2lhs_head =@nLHSRowId and ch.chrg_code='@ADV'))                  
                  
from tbl_lhs_charges lch join tbl_chrg_head ch with(nolock) on lch.lhs_chrg_hd2chrg_hd=ch.row_id                  
where lhs_chrg_det2lhs_head =@nLHSRowId and ch.chrg_code='@BAL'        
    
            
END 