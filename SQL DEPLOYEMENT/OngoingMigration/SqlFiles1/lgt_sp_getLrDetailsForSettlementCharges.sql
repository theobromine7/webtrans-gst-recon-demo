/* 
   Date          : 09-09-2024
   SP Name       : lgt_sp_getLrDetailsForSettlementCharges
   Description   : This SP will get lr details to apply for settlement contract charges to DRS
   Customer      : BATCO specific
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getLrDetailsForSettlementCharges' and type = 'P')
begin
   drop procedure lgt_sp_getLrDetailsForSettlementCharges;
end

go

create procedure lgt_sp_getLrDetailsForSettlementCharges(
   @nDrsRowId int
)   
as
begin 
	select coreqry.* from (
	select b.row_id as lr_head_row_id, c.row_id as lr_dtl_row_id, b.lr_con2bc_cust,
		cast(row_number() over (PARTITION BY b.row_id order by b.row_id, c.row_id) as int) as dtl_line_no,
		c.item_qty, c.item_act_wt, c.item_charged_wt, 
		c.lr_items2app_elm as ItemType_Code, (select elm_ref from tbl_app_list_elm where row_id = c.lr_items2app_elm) as ItemType_Text,
		c.lr_pkg_type2app_elm as PackingType_Code, (select elm_ref from tbl_app_list_elm where row_id = c.lr_items2app_elm) as PackingType_Text,
		c.lr_gen_units2app_elm as GeneralUnits_Code, (select elm_ref from tbl_app_list_elm where row_id = c.lr_gen_units2app_elm) as GeneralUnits_Text
	from tbl_temposheet_det a, tbl_lr_head b, tbl_lr_details c
	where a.ts_det2lr_head = b.row_id	
	and   c.lr_details2lr_head = b.row_id
	and   a.ts_det2ts_head = @nDrsRowId
	) coreqry
	where coreqry.dtl_line_no = 1;
end;

go

/*
	exec lgt_sp_getLrDetailsForSettlementCharges @nDrsRowId = 268938342;	
*/