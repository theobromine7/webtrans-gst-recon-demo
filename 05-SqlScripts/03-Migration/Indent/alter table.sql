alter table TBL_indent_HEAD  add  MultiAddress nvarchar(max), MultipointPickupDelivery bit  ,pod_station int

alter table TBL_Lar_DETails add
lar_details2lR_head int
,ArrivedAtDest date

alter table   TBL_Lar_DETails
add UnloadAtDest date

alter table TBL_LHS_DET
add dt_arrived_at_origin date


alter table TBL_ADDRESS add
party2bus_cust int

alter table tbl_bus_cust
add party_belongsto_customer int

alter table TBL_LAR_DETAILS
add lar_details2lhs_head int

--select cancelled_by,cancelled_on,CancelRemark,* from  TBL_LHS_HEAD  
alter table TBL_LHS_HEAD
add cancelled_by int,
cancelled_on date,
CancelRemark varchar(100)


