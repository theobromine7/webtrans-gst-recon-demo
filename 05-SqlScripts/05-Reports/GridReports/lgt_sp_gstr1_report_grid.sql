if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_gstr1_report_grid' and type = 'P')
begin
   drop procedure lgt_sp_gstr1_report_grid;
end

go
-- lgt_sp_gstr1_report_grid '2026-10-01','2026-10-31','268436500'
Create procedure lgt_sp_gstr1_report_grid(  
 @sFromDate varchar(10),   
 @sToDate varchar(10),   
 @sBranches varchar(max)
)     
as  
begin   
 declare @dFromDate datetime2 = cast(@sFromDate as datetime2);  
 declare @dToDate datetime2 = dateadd(day, 1, cast(@sToDate as datetime2));  -- exclusive upper bound, keeps full To Date and stays index friendly  
  
 declare @aBranches table (branch_row_id int primary key);  
  
 declare @aStateMaster table (state_row_id int primary key, state_name varchar(200));  
  
 -- branch -> primary address -> state  
 declare @aBranchMaster table (  
  branch_row_id int primary key, branch_name varchar(300), branch_gstin varchar(50),  
  state_row_id int, state_name varchar(200)  
 );  
  
 declare @aSalesData table (  
  bill_row_id int,  
  vch_row_id int,  
  bill_type varchar(100),  
  bill_no varchar(50),  
  bill_date datetime2,  
  vch_no varchar(100),  
  vch_date datetime2,  
  narration varchar(8000),  
  branch_row_id int,  
  from_state_name varchar(200),  
  bill_branch varchar(300),  
  branch_gstin varchar(50),  
  party_row_id int,  
  party_name varchar(8000),  
  party_type varchar(300),  
  to_state_row_id int,  
  to_state_name varchar(200),  
  party_gstin varchar(50),  
  sac varchar(50),  
  gst_rate float,  
  taxable_value float,  
  igst float,  
  cgst float,  
  sgst float,  
  ugst float,  
  grand_total float,  
  primary key (bill_row_id, gst_rate)  
 );  
  
 /* Stage 0 - Get all master data in temp tables */  
 insert into @aBranches (branch_row_id)   
 select a.row_id  
 from tbl_branch a  
 where exists (  
  select cast(val as int)   
  from dbo.fn_String_To_Table(@sBranches, ',', 1)   
  where cast(val as int) = a.row_id  
 );  
  
 insert into @aStateMaster (state_row_id, state_name)  
 select row_id, isnull(state_name,'') from tbl_state;  
  
 insert into @aBranchMaster (branch_row_id, branch_name, branch_gstin, state_row_id, state_name)  
 select br.row_id, isnull(br.branch_name,''), isnull(addr.gst_no,''), isnull(addr.address2state,0), isnull(st.state_name,'')  
 from tbl_branch br  
  left join @aBranches branch_filter on br.row_id = branch_filter.branch_row_id  
  left outer join tbl_address addr on br.br_primary_add2address = addr.row_id  
  left outer join @aStateMaster st on addr.address2state = st.state_row_id;  
  
 print concat(cast(getdate() as varchar), ' Debug 00 master data build completed, branch count = ', cast(@@rowcount as varchar));    
  
 /* Stage 01 - Get/build sales invoice base data set (one row per bill per GST rate) */  
 /* vch = exactly ONE voucher per bill (_f_row_id = bill row_id). If _f_row_id also matches vouchers of other   
    modules, the voucher whose doc_num / voucher_no equals the bill no is preferred, then the latest voucher. */  
 insert into @aSalesData   
  (  
   bill_row_id, vch_row_id, bill_type, bill_no, bill_date,  
   vch_no, vch_date, branch_row_id,  
   party_row_id, to_state_row_id, sac,  
   gst_rate, taxable_value, igst, cgst, sgst, ugst, grand_total  
  )  
 select sales.row_id, vch.vch_row_id,  
  isnull(sales.chal_sale_sub_type,''),  
  isnull(sales.challen_id,''), sales.create_dt,  
  isnull(vch.voucher_no, isnull(vch.doc_num,'')), vch.vch_date,  
  isnull(vch.vmaster2branch, sales.chal_createdby2branch),  
  isnull(sales.chal_for2bus_cust,0), isnull(sales.part2state,0), isnull(sales.hsnsac_no,''),  
  isnull(sales_dtl.Rate,0),  
  sum(isnull(sales_dtl.grand_total,0)) - (sum(isnull(sales_dtl.IGST,0)) + sum(isnull(sales_dtl.CGST,0)) + sum(isnull(sales_dtl.SGST,0)) + sum(isnull(sales_dtl.UGST,0))),  
  sum(isnull(sales_dtl.IGST,0)), sum(isnull(sales_dtl.CGST,0)), sum(isnull(sales_dtl.SGST,0)), sum(isnull(sales_dtl.UGST,0)),  
  sum(isnull(sales_dtl.grand_total,0))  
 from tbl_challen_head_sales sales   
  outer apply (  
   select top 1 vmaster.row_id as vch_row_id, vmaster.voucher_no, vmaster.doc_num, vmaster.vch_date,  
    vmaster.vmaster2branch, vmaster.vmaster2vouchertype  
   from tbl_vmaster vmaster  
   where vmaster._f_row_id = sales.row_id  
   order by case when vmaster.doc_num = sales.challen_id or vmaster.voucher_no = sales.challen_id then 0 else 1 end,  
    vmaster.row_id desc  
  ) vch  
  left join @aBranches branch_filter on isnull(vch.vmaster2branch, sales.chal_createdby2branch) = branch_filter.branch_row_id  
  left outer join tbl_vouchertype vch_type on vch.vmaster2vouchertype = vch_type.row_id  
  left outer join tbl_challen_details_sales sales_dtl on sales_dtl.chal_for2chal_head = sales.row_id  
 where sales.create_dt >= @dFromDate and sales.create_dt < @dToDate  
 group by sales.row_id, vch.vch_row_id, sales.chal_sale_sub_type, sales.challen_id, sales.create_dt,  
  vch.voucher_no, vch.doc_num, vch.vch_date, vch.vmaster2branch, sales.chal_createdby2branch,  
  sales.chal_for2bus_cust, sales.part2state, sales.hsnsac_no, isnull(sales_dtl.Rate,0);  
  
 print concat(cast(getdate() as varchar), ' Debug 01 base sales invoice selected count = ', cast(@@rowcount as varchar));    
  
 /* Stage 02 - Get other data for report before selecting final result SQL */  
 update @aSalesData   
 set   
  narration = isnull(vmaster.vch_remarks,''),  
  from_state_name = isnull(branch_master.state_name,''),  
  bill_branch = isnull(branch_master.branch_name,''),  
  branch_gstin = isnull(branch_master.branch_gstin,''),  
  party_name = isnull(party.cust_name,''),  
  party_type = isnull(party_type.name,''),  
  party_gstin = isnull(party.billing_party_gst_no,''),  
  to_state_name = isnull(to_state.state_name,'')  
 from @aSalesData sales_data    
  left outer join tbl_vmaster vmaster on sales_data.vch_row_id = vmaster.row_id  
  left outer join @aBranchMaster branch_master on sales_data.branch_row_id = branch_master.branch_row_id  
  left outer join tbl_bus_cust party on sales_data.party_row_id = party.row_id  
  left outer join tbl_app_list_elm party_type on party.bc_type2app_elm = party_type.row_id  
  left outer join @aStateMaster to_state on sales_data.to_state_row_id = to_state.state_row_id;  
  
 print concat(cast(getdate() as varchar), ' Debug 02 party, branch and state data combined to report data set completed');    
  
 select row_number() over(order by sales_data.bill_date, sales_data.bill_no, sales_data.gst_rate) as SrNo,  
  isnull(sales_data.bill_type,'') as Type,  
  isnull(sales_data.bill_no,'') as BillNo, isnull(format(sales_data.bill_date,'dd/MM/yyyy'),'') as BillDate,  
  isnull(sales_data.vch_no,'') as VchNo, isnull(format(sales_data.vch_date,'dd/MM/yyyy'),'') as VchDate,  
  isnull(sales_data.narration,'') as Narration,  
  isnull(sales_data.from_state_name,'') as BillFromState, isnull(sales_data.bill_branch,'') as BillBranch, isnull(sales_data.branch_gstin,'') as GSTIN,  
  isnull(sales_data.party_name,'') as PartyName, isnull(sales_data.party_type,'') as PartyType,  
  isnull(sales_data.to_state_name,'') as BillToState, isnull(sales_data.party_gstin,'') as BillPartyGSTIN,  
  isnull(sales_data.sac,'') as SAC, isnull(sales_data.gst_rate,0) as GSTRate,  
  isnull(sales_data.taxable_value,0) as TotalTaxableValue,  
  isnull(sales_data.igst,0) as IGST, isnull(sales_data.cgst,0) as CGST, isnull(sales_data.sgst,0) as SGST, isnull(sales_data.ugst,0) as UGST,  
  isnull(sales_data.grand_total,0) as GrandTotal  
 from @aSalesData sales_data  
 order by sales_data.bill_date, sales_data.bill_no, sales_data.gst_rate;  
  
 print concat(cast(getdate() as varchar), ' Debug 03 report execution completed');    
final_exit:  
   
end;