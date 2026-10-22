                    
-- tbl_lr_head  where lr_id='T2020/017445'                    
 --  jwf_sp_lr_ApplyContract  268453570   tbl                        
Alter  PROCEDURE [dbo].[jwf_sp_lr_ApplyContract] -- 268436041                          
@nLrRowId int--,                          
,@nFreightLr int = -1                        
as                           
Begin                          
                        
                        
declare @dDocDate date = getdate(), @dDeliveryDate date=null,                        
@nMovementType int = null, @nTransportMode int = null, @nCustomer int, @nConsignor int,                          
@nConsignee int, @nVehicleType int = null, @nServiceType int =null, @nTarrifType int = null,                          
@nBillingType int = 268435540,@nContractType int = 268435573, --Sales                          
 @nFromBranch int, @nGrandTotal float = 0, @sRoute varchar(100) =''                        
 , @IsExpress bit=0, @nUnionCount int, @dExpectedCollectionDate datetime, @nTatDays int=0, @nTatDaysExpress int=0, @nHoliday int=0,                        
  @dScheduleDate datetime, @nIndentRowId int, @nLocation int, @nLrOpsStatus int, @dCreateDate datetime, @dDepartFromOrigine datetime,                    
  @dRevisedScheduleDate datetime;                          
                          
                         
declare @sContractId varchar(50), @nRowId int, @nRate float, @nFreight float, @nDistance float                        
  ,@nFSC float, @nUnionCharges float, @nExpressCharges float, @nstopoverCharges float, @nEmptyRunCharges float  ;                          
                          
--master data                          
declare @nCHFreight int = 268435583, @nBPBooking int = 268435565, @nStatus_EmptyRun int = 999436000,                      
  @nAdhoc int=268635542, @nDedicatedDaily int=68435737,@nDedicatedMonthly int =998435573;                          
                     
  declare @nSGST float=0, @nCGST float=0, @nIGST float=0, @nUGST float =0                    
                    
--Validate                        
declare @isLhsCreated int =0, @nCurrentFreight float;                        
select @isLhsCreated = count(1) from TBL_LHS_DET a with(nolock)  where  a.row_id2lr_head = @nLrRowId                        
select @nCurrentFreight=amount from TBL_LR_CHARGES with(nolock) where lr_chrg_hd2chrg_hd=@nCHFreight and [lr_chrg_bp2app_elm] = @nBPBooking and lr_chrg_item2lr_head=@nLrRowId                         
                        
                        
--select @dDeliveryDate = max(a.ActDept_DtTm2Dest),@dDepartFromOrigine= max(a.ActDept_DtTm2Org)     
--from  Carrier_data a with(nolock) inner join tbl_lr_head b with(nolock)     
--on a.indent_rowid2indent_head = b.indentid2indent_head                          
--where  b.row_id = @nLrRowId                        
                        
                        
select @dDocDate=creation_dt, @dCreateDate=creation_dt, @nMovementType = movement_type2app_elm,  @nTransportMode = lr_transmode2app_elm, @nCustomer = lr_billingparty2bc_cust,                          
  @nConsignor = lr_cor2bc_cust, @nConsignee = lr_con2bc_cust , @nVehicleType= lr_vehicle_type2app_elm,                          
  @nServiceType = lr_type2app_elm, @nTarrifType = tarrif_type2App_elm, @nBillingType = lr_payment_type2app_elm,                          
 @sRoute= isnull([route],''), @nFromBranch = lr_frm2branch                          
 ,@IsExpress = isnull(is_express,0),@nIndentRowId = indentid2indent_head                        
 ,@nLocation = location2location, @nLrOpsStatus = lr_ops_status2app_elm                      
from tbl_lr_head with(nolock) where row_id = @nLrRowId;                          
                         
select @dExpectedCollectionDate=expected_collection_date     
from tbl_indent_head with(nolock) where row_id = @nIndentRowId --reporting_date                        
                          
  --set @dDocDate = isnull(@dDeliveryDate,@dDocDate);                                                 
 --Fetch FSC rate                         
 --select @nFSC = fscharges from tbl_fsc where [month]=datename(month,@dDocDate) and [year]= year(@dDocDate)                        
     select @nFSC = fscharges from tbl_fsc with(nolock) where PartyRowId=@nCustomer and start_date <= cast(@dDocDate as date)   and end_date >= cast(@dDocDate as date)                  
              
--Fetch contract rate                          
select @nRowId=row_id, @sContractId=Contract_id, @nRate= rate, @nDistance = distance, @nFreight = (rate * distance)                            
  , @nUnionCharges = isnull(union_charges,0), @nExpressCharges = isnull(Express_charges,0)                        
   , @nstopoverCharges = isnull(stop_over_charges,0)                          
  ,@nEmptyRunCharges  = isnull(empty_run_charges,0)                        
  ,@nTatDays =tat_days, @nTatDaysExpress = tat_days_express                        
from tbl_contract_head a  with(nolock)                         
where inactive=0 and @dDocDate  between a.start_date and a.end_date                           
and movement_type2app_list_elm = @nMovementType and transport_mode2app_list_elm = @nTransportMode                           
and customer2bus_cust = @nCustomer and consignor2bust_cust = @nConsignor and consignee2bust_cust = @nConsignee                           
and vehicle_type2vehicle_type = @nVehicleType and service_type2app_list_elm = @nServiceType                           
and tariff_type2app_list_elm = @nTarrifType and a.billing_type2app_list_elm = @nBillingType                          
and isnull(a.[route],'') = @sroute                         
      
               
--- calculate schedule Date                        
 set @nTatDays = case when @IsExpress = 1 then @nTatDaysExpress else @nTatDays end                        
                         
 Set @dScheduleDate = DATEADD(day, isnull(@nTatDays,0), @dExpectedCollectionDate)                      
                        
 select @nHoliday  = count(1)  from TBL_HOLIDAY with(nolock)     
 where [date] between @dExpectedCollectionDate and @dScheduleDate and [LOCATION]=@nLocation                      
                      
 -- Add holiday                      
 set @nTatDays = @nTatDays + isnull(@nHoliday,0);                      
 Set @dScheduleDate = DATEADD(day, isnull(@nTatDays,0), @dExpectedCollectionDate)                      
 if DATENAME(weekday,@dScheduleDate) = 'Sunday' Begin                      
 --SELECT @dScheduleDate = DATEADD(day, 1, @dScheduleDate)                      
 set @nTatDays = @nTatDays + 1;                      
 End                       
                      
 Set @dScheduleDate = DATEADD(day, isnull(@nTatDays,0), @dExpectedCollectionDate)                       
 if @dDepartFromOrigine is not null begin                     
 Set @dRevisedScheduleDate = DATEADD(day, isnull(@nTatDays,0), @dDepartFromOrigine)                       
 end                     
                    
  select @nCGST=isnull(CGST,0), @nSGST=isnull(SGST,0), @nIGST=isnull(IGST,0), @nUGST=isnull(UGST,0) from  dbo.fn_GetPartyGST_Inrow(@nCustomer,@dDocDate,0)                    
                      
 if ( @nRowId > 0)                        
  Begin   
   print 'found contract rate'                            
   ----------------------------------------------------------------------------                          
    --1 Freight                        
    --if (@nFreightLr > 0 and @nFreightLr !=@nLrRowId) Begin                        
    -- set @nFreight = 0;                        
    --end                        
    --else if (@isLhsCreated > 0)Begin                        
    --set @nFreight = @nCurrentFreight;  --if lhs is created then do not calculate freight                        
    --End                        
                        
  if (@nLrOpsStatus = @nstatus_emptyrun) begin                      
   set @nFSC = ((@nFSC/100) * @nEmptyRunCharges)  -- if status is empty return then FSC will be aplied on empty run charges                      
   exec jwf_sp_lr_UpdateCharges @nLrRowId, '@ERC', @nBPBooking, @nEmptyRunCharges, @nFromBranch                        
   exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FRT', @nBPBooking, 0, @nFromBranch                        
  end else begin     
     
   print '@nFSC'                   
                    
    set @nFSC = ((@nFSC/100) * @nFreight)   
  --print @nFSC        
  -- print '@nFSC1'            
  -- select @nFreight      
     
--select cast(cast(@nFreight as decimal(12,2)) as float)    
   exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FRT', @nBPBooking, @nFreight, @nFromBranch    
     print 'test0'                      
   exec jwf_sp_lr_UpdateCharges @nLrRowId, '@ERC', @nBPBooking, 0, @nFromBranch     
     print 'test1'                   
     end                      
                      
  -- exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FRT', @nBPBooking, @nFreight, @nFromBranch                        
                      
   ----2 Stopover                        
   -- if (@nFreightLr > 0 and @nFreightLr != @nLrRowId) Begin                        
   --exec jwf_sp_lr_UpdateCharges @nLrRowId, '@SPC', @nBPBooking, @nstopoverCharges, @nFromBranch end                        
                          
   --3 express charges                        
   set @nExpressCharges = case when @IsExpress >0 then @nExpressCharges else 0 end                        
   exec jwf_sp_lr_UpdateCharges @nLrRowId, '@EXP', @nBPBooking, @nExpressCharges, @nFromBranch                        
                        
   --4 Union charges                        
   --set @nUnionCharges = case when @nUnionCount >0 then (@nUnionCharges * @nUnionCount) else 0 end                        
   exec jwf_sp_lr_UpdateCharges @nLrRowId, '@UAC', @nBPBooking, @nUnionCharges, @nFromBranch                        
                        
                        
   --5 @FSC                        
   --if (@nserviceType = @nAdhoc or @nTarrifType=@nDedicatedDaily) begin -- if Adhoc then FSC will be 0                      
   --exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FSC', @nBPBooking, 0, @nFromBranch                        
   --end else begin                      
   --exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FSC', @nBPBooking, @nFSC, @nFromBranch                 
           print 'test2'              
   if (@nserviceType = @nAdhoc ) begin -- if Adhoc then FSC will be 0                      
   exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FSC', @nBPBooking, 0, @nFromBranch                    
  end               
  --else if ( @nTarrifType=@nDedicatedDaily) and @nLocation <> 1 begin -- if Dedicated then FSC will be 0    except thiruullur location                  
  -- exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FSC', @nBPBooking, 0, @nFromBranch                        
  --  end             
  else if( (@nTarrifType=@nDedicatedDaily or  @nTarrifType=@nDedicatedMonthly) and @nLocation in (2,4,5))          
  begin          
  if (cast(@dDocDate as date) <'2022-03-01')            
   begin            
   exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FSC', @nBPBooking, 0, @nFromBranch             
   end            
   else            
   begin              
   exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FSC', @nBPBooking, @nFSC, @nFromBranch           
   end          
  end            
   else if ( (@nTarrifType=@nDedicatedDaily  or  @nTarrifType=@nDedicatedMonthly)  and (@nLocation not in (1,3)))  begin -- if Dedicated then FSC will be 0    except thiruullur and Aurangabad location  and date >= 01-01-2022                
    exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FSC', @nBPBooking, 0, @nFromBranch                  
    end            
  else             
  begin                
  if ((@nTarrifType=@nDedicatedDaily or  @nTarrifType=@nDedicatedMonthly)  and @nLocation =3 and cast(@dDocDate as date) <'2022-01-01')            
   begin            
   exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FSC', @nBPBooking, 0, @nFromBranch             
   end                  
   exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FSC', @nBPBooking, @nFSC, @nFromBranch                        
 end                      
                    
         print 'test3'                 
  --GST calculation                    
   select @nGrandTotal = sum(isnull(amount,0)) from TBL_LR_CHARGES a join TBL_CHRG_HEAD b on a.lr_chrg_hd2chrg_hd=b.row_id                    
   where  [lr_chrg_bp2app_elm] = @nBPBooking  and b.chrg_code not in ('@SGS','@CGS','@IGS','@UGS')                    
               and lr_chrg_item2lr_head=@nLrRowId                      
  set @nGrandTotal = isnull(@nGrandTotal,0)                     
                      
  set @nSGST = ((@nSGST/100) * @nGrandTotal)                     
  exec jwf_sp_lr_UpdateCharges @nLrRowId, '@SGS', @nBPBooking, @nSGST, @nFromBranch                        
                    
  set @nCGST = ((@nCGST/100) * @nGrandTotal)                      
  exec jwf_sp_lr_UpdateCharges @nLrRowId, '@CGS', @nBPBooking, @nCGST, @nFromBranch                      
                    
  set @nIGST = ((@nIGST/100) * @nGrandTotal)            
  exec jwf_sp_lr_UpdateCharges @nLrRowId, '@IGS', @nBPBooking, @nIGST, @nFromBranch                      
                    
  set @nUGST = ((@nUGST/100) * @nGrandTotal)                      
  exec jwf_sp_lr_UpdateCharges @nLrRowId, '@UGS', @nBPBooking, @nUGST, @nFromBranch                      
                    
                    
   --Grand total                        
   select @nGrandTotal = sum(amount) from TBL_LR_CHARGES with(nolock) where  [lr_chrg_bp2app_elm] = @nBPBooking                          
    and lr_chrg_item2lr_head=@nLrRowId                        
                             
   set @nGrandTotal = cast(cast(@nGrandTotal as decimal(12,2)) as float)                      
                      
   --update TBL_LR_HEAD set distance = @nDistance, quatation_no= @sContractId, grand_total = @nGrandTotal                          
   --,reporting_date = @dScheduleDate, revised_schedule_date = @dRevisedScheduleDate , tat_days = @nTatDays                       
   --where row_id = @nLrRowId ;                          
                         
   -- update TBL_indent_HEAD set quatation_no= @sContractId, reporting_date = @dScheduleDate  , tat_days = @nTatDays                      
   --, revised_schedule_date = @dRevisedScheduleDate                    
   --where row_id = @nIndentRowId ;            
           
    update lrh set lrh.distance = @nDistance, lrh.quatation_no= @sContractId, lrh.grand_total = @nGrandTotal                          
   ,lrh.reporting_date = case when isnull(indh.Is_UserInputExpectedDeliveryDate,0)=1 then lrh.reporting_date else           
   case when indh.indent_mode2app_list_elm =(select top 1 row_id from TBL_APP_LIST_ELM with(nolock) where list_elm2app_list=997435551 and elm_ref='BY_API')           
   then lrh.reporting_date else @dScheduleDate end end        
   , lrh.revised_schedule_date =  case when isnull(indh.Is_UserInputExpectedDeliveryDate,0)=1 then lrh.revised_schedule_date else           
   case when indh.indent_mode2app_list_elm =(select top 1 row_id from TBL_APP_LIST_ELM with(nolock) where list_elm2app_list=997435551 and elm_ref='BY_API')           
   then lrh.revised_schedule_date else @dRevisedScheduleDate end end          
    , lrh.tat_days = @nTatDays            
 from   TBL_LR_HEAD lrh join   TBL_indent_HEAD indh with(nolock) on indh.row_id=lrh.indentid2indent_head               
   where lrh.row_id = @nLrRowId ;                          
                         
    update TBL_indent_HEAD set quatation_no= @sContractId        
 , reporting_date =  case when isnull(Is_UserInputExpectedDeliveryDate,0)=1 then reporting_date else           
   case when indent_mode2app_list_elm =(select top 1 row_id from TBL_APP_LIST_ELM with(nolock) where list_elm2app_list=997435551 and elm_ref='BY_API')           
   then reporting_date else @dScheduleDate end end  , tat_days = @nTatDays                      
   , revised_schedule_date = case when isnull(Is_UserInputExpectedDeliveryDate,0)=1 then revised_schedule_date else           
   case when indent_mode2app_list_elm =(select top 1 row_id from TBL_APP_LIST_ELM with(nolock) where list_elm2app_list=997435551 and elm_ref='BY_API')           
   then revised_schedule_date else @dRevisedScheduleDate end end                     
   where row_id = @nIndentRowId ;          
                         
 END                        
 else                      
 Begin                      
        print 'not found contract rate'                
                     
    --5 @FSC                      
   if (@nLrOpsStatus = @nstatus_emptyrun) begin                      
   -- fetch Empty run charges from LR                    
   set @nEmptyRunCharges =0                    
    select @nEmptyRunCharges = isnull(amount,0) from TBL_LR_CHARGES with(nolock) where  [lr_chrg_bp2app_elm] = @nBPBooking                          
    and lr_chrg_item2lr_head=@nLrRowId   and lr_chrg_hd2chrg_hd=  (select row_id from TBL_CHRG_HEAD with(nolock) where chrg_code= '@ERC')                       
  set @nEmptyRunCharges = isnull(@nEmptyRunCharges,0)                    
                       
   set @nFSC = ((@nFSC/100) * @nEmptyRunCharges)  -- if status is empty return then FSC will be aplied on empty run charges                      
                      
  exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FRT', @nBPBooking, 0, @nFromBranch                     end else begin                    
  -- Fetch freight from LR                    
   select @nFreight = isnull(amount,0) from TBL_LR_CHARGES with(nolock) where  [lr_chrg_bp2app_elm] = @nBPBooking                          
    and lr_chrg_item2lr_head=@nLrRowId   and lr_chrg_hd2chrg_hd=  (select row_id from TBL_CHRG_HEAD with(nolock) where chrg_code= '@FRT')                          
   set @nFreight = isnull(@nFreight,0)                     
   set @nFSC = ((@nFSC/100) * @nFreight)                      
                    
   exec jwf_sp_lr_UpdateCharges @nLrRowId, '@ERC', @nBPBooking, 0, @nFromBranch                     
  end                      
                      
    if (@nserviceType = @nAdhoc ) begin -- if Adhoc then FSC will be 0                      
   exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FSC', @nBPBooking, 0, @nFromBranch                    
  end              
   --else if ( @nTarrifType=@nDedicatedDaily) and @nLocation <> 1 begin -- if Dedicated then FSC will be 0    except thiruullur location                  
   --exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FSC', @nBPBooking, 0, @nFromBranch                        
   -- end              
     else if( (@nTarrifType=@nDedicatedDaily or  @nTarrifType=@nDedicatedMonthly) and @nLocation in (2,4,5))          
  begin          
  if (cast(@dDocDate as date) <'2022-03-01')            
   begin            
   exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FSC', @nBPBooking, 0, @nFromBranch             
   end            
   else           
   begin               
   exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FSC', @nBPBooking, @nFSC, @nFromBranch           
   end          
  end           
  else if ( (@nTarrifType=@nDedicatedDaily or  @nTarrifType=@nDedicatedMonthly)  and (@nLocation not in (1,3)))  begin -- if Dedicated then FSC will be 0    except thiruullur and Aurangabad location  and date >= 01-01-2022                
    exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FSC', @nBPBooking, 0, @nFromBranch             
                 
    end            
            
  else             
  begin                
  if ((@nTarrifType=@nDedicatedDaily or  @nTarrifType=@nDedicatedMonthly)  and @nLocation =3 and cast(@dDocDate as date) <'2022-01-01')            
   begin            
   exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FSC', @nBPBooking, 0, @nFromBranch             
   end                  
   exec jwf_sp_lr_UpdateCharges @nLrRowId, '@FSC', @nBPBooking, @nFSC, @nFromBranch                        
 end                    
                      
   --GST calculation                    
   select @nGrandTotal = sum(isnull(amount,0)) from TBL_LR_CHARGES a with(nolock) join TBL_CHRG_HEAD b with(nolock) on a.lr_chrg_hd2chrg_hd=b.row_id                    
   where  [lr_chrg_bp2app_elm] = @nBPBooking  and b.chrg_code not in ('@SGS','@CGS','@IGS','@UGS')                    
               and lr_chrg_item2lr_head=@nLrRowId                      
  set @nGrandTotal = isnull(@nGrandTotal,0)                     
                      
  set @nSGST = ((@nSGST/100) * @nGrandTotal)                     
  exec jwf_sp_lr_UpdateCharges @nLrRowId, '@SGS', @nBPBooking, @nSGST, @nFromBranch                      
                    
  set @nCGST = ((@nCGST/100) * @nGrandTotal)                      
  exec jwf_sp_lr_UpdateCharges @nLrRowId, '@CGS', @nBPBooking, @nCGST, @nFromBranch                      
                    
  set @nIGST = ((@nIGST/100) * @nGrandTotal)                      
  exec jwf_sp_lr_UpdateCharges @nLrRowId, '@IGS', @nBPBooking, @nIGST, @nFromBranch                      
                    
  set @nUGST = ((@nUGST/100) * @nGrandTotal)                      
  exec jwf_sp_lr_UpdateCharges @nLrRowId, '@UGS', @nBPBooking, @nUGST, @nFromBranch                       
                    
    --Grand total                        
    select @nGrandTotal = sum(isnull(amount,0)) from TBL_LR_CHARGES with(nolock) where  [lr_chrg_bp2app_elm] = @nBPBooking                          
     and lr_chrg_item2lr_head=@nLrRowId                           
                              
    update TBL_LR_HEAD set grand_total = @nGrandTotal, quatation_no= ''                           
    where row_id = @nLrRowId ;                        
 End                      
 normal_exit:                        
 print 'contract applied'                         
END 