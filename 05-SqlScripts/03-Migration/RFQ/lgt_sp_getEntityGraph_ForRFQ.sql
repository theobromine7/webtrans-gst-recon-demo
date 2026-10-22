--  lgt_sp_getEntityGraph_ForRFQ 2005 

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraph_ForRFQ') and type = 'P')

begin
   drop procedure lgt_sp_getEntityGraph_ForRFQ;
end
  
go
  
 --lgt_sp_getRfqEntityGraph -1
CREATE procedure [dbo].[lgt_sp_getEntityGraph_ForRFQ]  
(
@nEntityRowId int    
  ) 
as		
Begin   
  
Select 
RH.row_id,RH.rfq_id,Convert(nvarchar(100),RH.rfq_date)rfq_date ,  
RH.row_id2indent_head IndentHead_Code,I.lr_id IndentHead_Text,  
RH.from_city_id2city FromCity_Code,(select city_name from tbl_city where RH.from_city_id2city = row_id) FromCity_Text,  
RH.to_city_id2city ToCity_Code,(select city_name from tbl_city where RH.to_city_id2city = row_id) ToCity_Text,  
RH.row_id2veh_type VehicleType_Code,(select type_id from tbl_vehicle_type where RH.row_id2veh_type = row_id) as VehicleType_Text,  
RH.service_type2app_list_elm  ServiceType_Code,(select name from tbl_app_list_elm where RH.service_type2app_list_elm = row_id) as ServiceType_Text,    
RH.cargo_diamention,RH.cargo_weight,RH.row_id2branch,  
RH.row_id2bus_dept BusDept_Code,(select name from TBL_BUS_DEPT where RH.row_id2bus_dept = row_id) BusDept_Text,  
RH.row_id2bus_acc BusAcc_Code,(select name from TBL_BUS_ACC where RH.row_id2bus_acc = row_id) BusAcc_Text,  
RH.create_user2user,RH.create_date,RH.update_user2user,RH.update_date,  
RH.rfq_status RfqStatus_Code,
--(select name from TBL_APP_LIST_ELM where row_id=RH.rfq_status) as RfqStatus_Text,
case when isnull(RH.rfq_status,0)=2 Then 'Approved'  when isnull(RH.rfq_status,0)=3 Then 'Cancelled' else 'Initiated' end RfqStatus_Text,  
RH.rfq_round ,RH.approve_user as approveuser_Code, (select login_id from tbl_user where row_id=RH.approve_user )as approveuser_Text,
RH.approve_date,RH.Rfq_Cancel_By,RH.Rfq_Cancel_At,RH.Rfq_Cancel_Reason

--,Convert(float,10) CustomerBillingBaseFreight,
 ,(
    SELECT TOP 1 C.amount 
    FROM TBL_LR_CHARGES C
    INNER JOIN TBL_LR_HEAD H ON C.lr_chrg_item2lr_head = H.row_id
    WHERE 
      H.indentid2Indent_Head = RH.row_id2indent_head
      AND C.lr_chrg_hd2chrg_hd = 268435583
  ) AS CustomerBillingBaseFreight,
--Convert(float,20) FuelSurcharges,
 (
    SELECT TOP 1 amount 
    FROM TBL_LR_CHARGES C
    INNER JOIN TBL_LR_HEAD H ON C.lr_chrg_item2lr_head = H.row_id
    WHERE 
      H.indentid2Indent_Head = RH.row_id2indent_head
      AND C.lr_chrg_hd2chrg_hd = 268435634
  ) AS FuelSurcharges,
Convert(float,0) VendorPaymentCharges,
--(
--    SELECT TOP 1 amount 
--    FROM TBL_LR_CHARGES C
--    INNER JOIN TBL_LR_HEAD H ON C.lr_chrg_item2lr_head = H.row_id
--    WHERE 
--      H.indentid2Indent_Head = RH.row_id2indent_head
--      AND C.lr_chrg_hd2chrg_hd = 268435610
--  ) AS VendorPaymentCharges,
Convert(float,0) ProfitInINR,
Convert(float,0) ProfitPercentage
from TBL_RFQ_HEAD   RH   
Inner join DBo.TBL_INDENT_HEAD I on I.row_id=RH.row_id2indent_head  
Where RH.row_id=@nEntityRowId  
   
  
  -- select , * from TBL_LR_HEAD where indentid2Indent_Head=''
  --select * from TBL_LR_CHARGES where lr_chrg_hd2chrg_hd = 268435634 -- lr_chrg_hd2chrg_hd=268435583     lr_chrg_item2lr_head    indentid2Indent_Head
 

  --select * from TBL_CHRG_HEAD
  ;With Charges as(

SELECT row_id2rfq_entry,row_id2rfq_head,row_id2bus_cust,
    [Base freight] BaseFreight, [LR charges]  LRCharges, [Stopover charges] StopoverCharges, [Vehicle deviation charges]  VehicleDeviationCharges,
    [Expedite charges]  ExpediteCharges , [Union area charges]  UnionAreaCharges, [Detention charges] DetentionCharges ,
    [Mathadi charges]  MathadiCharges, [Warai charges]  WaraiCharges , [Crossdock charges]  CrossdockCharges , [Others]  Others 
FROM (
select row_id2rfq_entry,row_id2rfq_head,row_id2bus_cust,amount,case when chrg_code='@DET' then 'Detention charges' else title end title   
from TBL_RFQ_CHARGES rc 
inner join  dbo.TBL_CHRG_HEAD C on C.row_id=rc.row_id2chrg_head
where rc.row_id2rfq_head =@nEntityRowId
) AS SourceTable
PIVOT ( SUM(amount) FOR title IN ([Base freight], [LR charges], [Stopover charges], [Vehicle deviation charges], [Expedite charges], 
                                [Union area charges], [Detention charges], [Mathadi charges], [Warai charges], [Crossdock charges], [Others])
) AS PivotedResult
 )



Select RE.row_id,RE.row_id2rfq_head,RE.row_id2bus_cust BusCust_Code,(select cust_name from tbl_bus_cust where RE.row_id2bus_cust = row_id) as BusCust_Text,   
RE.round,RE.create_date,isnull(RE.approve_status,0) approve_status, isnull(RE.approve_status,0) ApproveStatus_Code,Case When RE.approve_status =1 then 'Approved' else'' end ApproveStatus_Text,  
--RE.row_id2rfq_vendor_email,  
RE.submit_status SubmitStatus_Code , Case When RE.submit_status =1 then 'Submited' end  SubmitStatus_Text,RE.Remark ,  
RE.vendor_email,  
isnull(RE.OpsStatus,'0') OpsStatus_Code, case when  isnull(RE.OpsStatus,0) =0 then 'New' WHEN  RE.OpsStatus=1 then 'Initiated' WHEN RE.OpsStatus=2 then 'Submited'                                        
    WHEN RE.OpsStatus=3 then 'Approved' WHEN RE.OpsStatus=4 then 'Email Failed'   END OpsStatus_Text,  
 --RE.approve_user ApproveUser_Code,  case when RE.opsstatus=3 then  ap.login_id end  ApproveUser_Text,  Re.approve_date ,
 RE.approve_user approveuser_Code ,(select login_id from tbl_user where row_id=RE.approve_user )as approveuser_Text,  Re.approve_date ,
 
 C.BaseFreight,C.LRCharges,C.StopoverCharges,C.VehicleDeviationCharges,C.ExpediteCharges,C.UnionAreaCharges,C.DetentionCharges,
 C.MathadiCharges,C.WaraiCharges,C.CrossdockCharges,C.Others,
--  (SELECT SUM(amount) 
--     FROM tbl_rfq_charges 
--     WHERE row_id2rfq_head = @nEntityRowId
--    ) AS TotalAmount
 
--from DBo.TBL_RFQ_ENTRY RE  
--left join DBo.TBL_USER ap on ap.row_id=RE.approve_user   
--left join Charges C on C.row_id2rfq_head=re.row_id2rfq_head And C.row_id2rfq_entry=RE.row_id  
--Where RE.row_id2rfq_head=@nEntityRowId  
 (
        SELECT SUM(amount)
        FROM tbl_rfq_charges 
        WHERE row_id2rfq_head = RE.row_id2rfq_head 
          AND row_id2rfq_entry = RE.row_id
    ) AS TotalAmount

FROM DBo.TBL_RFQ_ENTRY RE  
LEFT JOIN DBo.TBL_USER ap ON ap.row_id = RE.approve_user   
LEFT JOIN Charges C ON C.row_id2rfq_head = RE.row_id2rfq_head 
                   AND C.row_id2rfq_entry = RE.row_id  
WHERE RE.row_id2rfq_head = @nEntityRowId
order by RE.round desc
  --select * from TBL_RFQ_CHARGES
 
  
  
end 