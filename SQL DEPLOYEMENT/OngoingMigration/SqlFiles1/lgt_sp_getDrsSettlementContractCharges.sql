/* 
   Date          : 31-08-2024
   SP Name       : lgt_sp_getDrsSettlementContractCharges
   Description   : This SP will get DRS settlement contract charges
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getDrsSettlementContractCharges' and type = 'P')
begin
   drop procedure lgt_sp_getDrsSettlementContractCharges;
end

go

create procedure lgt_sp_getDrsSettlementContractCharges(
   @nDrsRowId int,
   @nLoginBranchRowId int
)   
as
begin 
   declare @nActiveRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');
   declare @nContractTypeRowId int = dbo.rwf_fn_getAppListElmRowId('CONTRACT_TYPES','PURCHASE');
   declare @nFinalizedRowId int = dbo.rwf_fn_getAppListElmRowId('CONTRACT_STATUS','CONTRACT_FINALIZED');
   declare @sTodayDate varchar(10) = format(getdate(), 'yyyy/MM/dd');
   declare @nBranchToBranchRowId int = dbo.rwf_fn_getAppListElmRowId('CONTRACT_GEOGRAPHY','BRANCH_TO_BRANCHES');

   declare @aContracts table (row_id int primary key, self_contract bit);
   declare @aGcConsignees table (consignee_row_id int);
   declare @aGeoScopes table (
         cntr_row_id int, geo_scope_row_id int, 
         item_type_row_id int, item_type_text varchar(100),
         packing_type_row_id int, packing_type_text varchar(100)
      );
   declare @aDrsSettleChargeRowIds table (charge_row_id int);
   
   --print 'Debug 01 ' + FORMAT(getdate(), 'HH:mm:ss.fff');    
   
   -- Qry#1 - get Hamali and door delivery charge row ids
   insert into @aDrsSettleChargeRowIds
      select row_id from tbl_chrg_head 
      where chrg_code in ('@DDR','@HML'); 
   
   -- Qry#2 - Get cosignee list to Filter/limit contrat charges 
   insert into @aGcConsignees
      select distinct 
         c.lr_con2bc_cust
      from tbl_temposheet_head a, tbl_temposheet_det b, tbl_lr_head c
      where b.ts_det2ts_head = a.row_id
      and   b.ts_det2lr_head = c.row_id
      and   a.row_id = @nDrsRowId;     
   
   -- Qry#3 - limit geo scopes to activce self contracts
   insert into @aContracts
      select distinct
         a.row_id, cast(isnull(self_contract, 0) as bit)
      from tbl_cntr_head a
      where a.cntr_validstatus2app_elm = @nActiveRowId
      and   a.cntr_status2app_elm = @nFinalizedRowId
      and   a.cntr_type2app_elm = @nContractTypeRowId
      and   isnull(self_contract, 0) = 1
      and  @sTodayDate between a.eff_dt and a.end_dt; 

   -- Qry#4 - geo scopes linked to login branch and branch to branch geo scopes only
   insert into @aGeoScopes
      select 
         a.row_id as cntr_row_id, b.row_id as geo_scope_row_id,
         b.mat_item2app_elm as item_type_row_id, 
            (select elm_ref from tbl_app_list_elm where b.mat_item2app_elm = row_id) as item_type_text,
         b.mat_pkg_type2app_elm as packing_type_row_id, 
            (select elm_ref from tbl_app_list_elm where b.mat_pkg_type2app_elm = row_id) as packing_type_text         
      from @aContracts a, tbl_cntr_geo_scope b, tbl_cntr_geo_scope_details c
      where b.cntr_geo2cntr_head = a.row_id
      and   c.cntr_geo_scp_det2cntr_geo_scp = b.row_id
      and   b.from_br2branch = @nLoginBranchRowId
      and   b.cntr_geo_type2app_elm = @nBranchToBranchRowId;
   
   -- Qry#5 - Get standard fields (from contract charges applicable to all 3 pages) linked to filtered geo scopes and charge tmpl
   select CoreQry.* from (
      select 
            b.row_id, a.geo_scope_row_id, right(c.chrg_code, 3) as chrg_code, d.cntr_cone2bus_cust as consignee_row_id,
            a.item_type_row_id as ItemType_Code, a.item_type_text as ItemType_Text, 
            a.packing_type_row_id as PackingType_Code, a.packing_type_text as PackingType_Text,
            b.chrg2chrg_head as ChargeHead_Code, (select title from tbl_chrg_head where row_id = b.chrg2chrg_head) as ChargeHead_Text,
            (select elm_ref from tbl_app_list_elm where b.chrge_scope2app_elm = row_id) as ChargeScopeTypeAsText,
            case (select elm_ref from tbl_app_list_elm where  b.chrge_scope2app_elm = row_id)
               when 'FOR' then 1
               when 'ABOVE' then 2
               when 'LESS_THAN' then 3
               when 'EACH' then 4
            end as ChargeScopeTypeAsInt,     
            cast(isnull(b.input1, 0) as int) as input1, cast(isnull(b.input2, 0) as int) as input2,      
            b.chrge_unit2app_elm as GeneralUnits_Code, (select elm_ref from tbl_app_list_elm where row_id = b.chrge_unit2app_elm) as GeneralUnits_Text,
            b.applychrge_unit2app_elm as ApplyChargeUnits_Code, (select elm_ref from tbl_app_list_elm where row_id = b.applychrge_unit2app_elm) as ApplyChargeUnits_Text,
            b.amount,
            b.chrg_apply2app_elm as ChargesUnits_Code, (select elm_ref from tbl_app_list_elm where row_id = b.chrg_apply2app_elm) as ChargesUnits_Text,
            case 
               when isnull(b.cntr_cd_vch_type2vehicl_type,0) = 0 then 0
               when b.cntr_cd_vch_type2vehicl_type = 0 then 0
               else b.cntr_cd_vch_type2vehicl_type
            end as VehicleTypeRowId,            
            b.extra_amount, 
            b.extra_chrg_units2app_elm as ExtraChargesUnits_Code, (select elm_ref from tbl_app_list_elm where row_id = b.extra_chrg_units2app_elm) as ExtraChargesUnits_Text
         from @aGeoScopes a, tbl_cntr_charge_scope_details b, tbl_chrg_head c, tbl_cntr_consgnee_det d   
         where b.cntr_chrge_det2cntr_geo_scope = a.geo_scope_row_id
         and   b.chrg2chrg_head = c.row_id
         and   d.cntr_consgnee_det2cntr_chrge_det = b.row_id
         and   d.cntr_cone2bus_cust in (select consignee_row_id from @aGcConsignees)
         and   b.chrg2chrg_head in (select charge_row_id from @aDrsSettleChargeRowIds)
      ) CoreQry       
      order by CoreQry.chrg_code, CoreQry.ChargeScopeTypeAsInt, CoreQry.ItemType_Code, CoreQry.PackingType_Code, CoreQry.input1;

      --print 'Debug 03 ' + FORMAT(getdate(), 'HH:mm:ss.fff'); 
Normal_Exit:

end;

go

/*
   exec lgt_sp_getDrsSettlementContractCharges @sDrsNo = '2275023717', @nLoginBranchRowId = 268436477;   -- 3 consignee, 4 GCs  268938342, 268436477
   exec lgt_sp_getDrsSettlementContractCharges @nDrsRowId = 268938342, @nLoginBranchRowId = 268436477;   -- 21 consignee and 61 GCs
   
*/