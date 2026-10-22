/* 
   Date          : 26-08-2024
   SP Name       : lgt_sp_getLrDetails
   Description   : This SP will get lr details to apply cash memo contract charges to LR
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getLrDetailsAndChrgTmpl' and type = 'P')
begin
   drop procedure lgt_sp_getLrDetailsAndChrgTmpl;
end

go

create procedure lgt_sp_getLrDetailsAndChrgTmpl(
   @nLrHeadRowId int,
   @sChrgTmplId varchar(30)
)   
as
begin 
   select 
      a.row_id, a.lr_details2lr_head, a.item_qty, a.item_act_wt, a.item_charged_wt, isnull(distance,0) as distance,  
      isnull(item_length,0) as item_length, isnull(item_height,0) as item_height, isnull(item_width,0) as item_width,
      a.lr_items2app_elm as ItemType_Code, (select elm_ref from tbl_app_list_elm where row_id = a.lr_items2app_elm) as ItemType_Text,
      a.lr_pkg_type2app_elm as PackingType_Code, (select elm_ref from tbl_app_list_elm where row_id = a.lr_pkg_type2app_elm) as PackingType_Text,
      a.lr_gen_units2app_elm as GeneralUnits_Code, (select elm_ref from tbl_app_list_elm where row_id = a.lr_gen_units2app_elm) as GeneralUnits_Text
   from tbl_lr_details a
   where a.lr_details2lr_head = @nLrHeadRowId;
   
   select  
      c.row_id, cast(row_number() over(order by b.rank) as int)-1 as chrg_index, 
      b.chrg_tmpl_det2chrg_head as ChargeHead_Code, c.title as ChargeHead_Text,
      c.chrg_code, cast(0 as float) as applied_amount, -1 as chrg_dtls_row_id
   from tbl_chrg_tmpl_def a, tbl_chrg_tmpl_det b, tbl_chrg_head c
   where b.chrg_tmpl_det2chrg_tmpl_def = a.row_id
   and   b.chrg_tmpl_det2chrg_head = c.row_id
   and   a.tml_id = @sChrgTmplId;   
end;

go

/*
   exec lgt_sp_getLrDetailsAndChrgTmpl @nLrHeadRowId = 271783628, @sChrgTmplId = 'LRCS';  
*/