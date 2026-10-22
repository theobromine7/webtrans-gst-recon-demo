

Alter Procedure  lgt_sp_getPartyHistoryDetails
-- lgt_sp_getPartyHistoryDetails '268770555',268436333
@PartyId bigint,
@nLoginBranch bigint= null
as

begin
if exists(Select top 1 a.row_id from  TBL_LR_HEAD a Where a.creation_dt >DateAdd(MOnth,-6,COnvert(DAte,a.creation_dt)) And A.lr_billingparty2bc_cust=@PartyId)
begin

Select  C.cust_name PartyName,Convert(nvarchar(20),format(C.createdate, 'yyyy-MM-dd')) PartyCreateDate,COnvert(int,DATEDIFF(DAY,C.createdate,getdate())) PartyAgeInDay,
  CB.branch_name BranchName , COnvert(int,Count(a.row_id) ) DocCount,Convert(int,sum(a.lr_total_qty)) TotalQty,COnvert(int,Sum(a.lr_total_weight)) TotalWeight 
 ,Convert(nvarchar(20),format(max(a.creation_dt), 'yyyy-MM-dd')) LastDocCreationDt
 
 from   TBL_LR_HEAD a 
 inner join TBL_BUS_CUST C on C.row_id=a.lr_billingparty2bc_cust
 inner join TBL_BRANCH B on B.row_id=a.lr_frm2branch
 inner join TBL_BRANCH CB on Cb.row_id=B.rep_branch2branch


 Where a.creation_dt >DateAdd(month,-6,COnvert(DAte,a.creation_dt)) And A.lr_billingparty2bc_cust=@PartyId 
 group by cb.branch_name , C.cust_name,C.createdate 
 Order by Convert(nvarchar(20),format(max(a.creation_dt), 'yyyy-MM-dd')) desc

 end
 else
 begin 
Select top 1 C.cust_name PartyName,Convert(nvarchar(20),format(C.createdate, 'yyyy-MM-dd')) PartyCreateDate,DATEDIFF(DAY,C.createdate,getdate()) PartyAgeInDay
 from TBL_BUS_CUST C  Where c.row_id=@PartyId 
 end

 end
-- 	History, last six month from station wise
--	Show last booking date controlling branch wise
--	Party creation date & age
--	Docket count, qty, weight.
	
--Party Creation Date, party Age, from Branch Wise doc No, Sum Qty, Sum Weight,



