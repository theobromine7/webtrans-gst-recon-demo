  
--select * from TBL_APP_CONFIG_VAR where var_name='TS_SET_BALANCELRLOCK'
if exists(select 1 from sys.objects where lower(name) = 'SP_Balance_pay_Lock_ontemposheet' and type = 'P')
begin
   drop procedure SP_Balance_pay_Lock_ontemposheet;
end

go
  -- SP_Balance_pay_Lock_ontemposheet 'WALK IN'
create  PROCEDURE [dbo].[SP_Balance_pay_Lock_ontemposheet]     
@cust_nm varchar(max)    
as    
Begin                       
        
  declare @custnm as table (custname varchar(300))  
DECLARE @isApplycndtn INT=0;
SELECT @isApplycndtn = ISNULL(def_value, 0)
FROM TBL_APP_CONFIG_VAR
WHERE var_name = 'TS_SET_BALANCELRLOCK';
--select @isApplycndtn
  insert into @custnm select val from fn_String_To_Table(@cust_nm,',',1)       
      
select  b.cust_name,b.row_id 'cust_rowid'   from TBL_settlement_detail sd                     
 inner join tbl_lr_head l   with (nolock) on l.row_id = sd.lr2lr_head      
 left join TBL_BUS_CUST b   with (nolock) on b.row_id = l.lr_billingparty2bc_cust      
inner join @custnm custnm on custnm.custname = b.cust_name      
LEFT OUTER JOIN  tbl_impacted_docs id   with (nolock) on l.row_id = id.foc_row_id and id.foc_obj_id=20     
where --lr2lr_head = 805978025 and    
 isnull(payment_status2app_elm,0)= 268435634     
 and   not exists (    
select  lr2lr_head  from TBL_settlement_detail cashset where cashset.lr2lr_head =     
sd.lr2lr_head   and    isnull(payment_status2app_elm,0) <>    
268435634)     
and l.lr_payment_type2app_elm=268435463  --and ch.cntr_party2bus_cust is null              
and isnull(b.is_logistics,0)=0   and  impacteddoc2case is  null 
and @isApplycndtn =1
and b.cust_name in (( select val from fn_String_To_Table(@cust_nm,',',1)))         
and convert(date,l.creation_dt) > '2022-04-01'                        
--and  ts_set_no='2100500020046'                      
group by  b.cust_name,b.row_id     
    
     
                      
end  