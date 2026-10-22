/* 
   Date          : 23-08-2024
   SP Name       : lgt_sp_getDrsContractCharges
   Description   : This SP will get and/or apply cash memo contract charges
   Calling       : When each GC is added into cash memo, API call made to get full GC details. Along this result
                   contract charges applied to this GC also goes as second result to UI
   Change        : 30-08-2024 name changed from 'lgt_sp_getCashMemoContractCharges' to 'lgt_sp_getDrsContractCharges'                  
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getDrsContractCharges' and type = 'P')
begin
   drop procedure lgt_sp_getDrsContractCharges;
end

go

create procedure lgt_sp_getDrsContractCharges(
   @sGcRowIds varchar(15),
   @nLoginBranchRowId int,
   @nPartyRowId int
)   
as
begin 
   declare @nActiveRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');
   declare @nContractTypeRowId int = dbo.rwf_fn_getAppListElmRowId('CONTRACT_TYPES','SALES');
   declare @nFinalizedRowId int = dbo.rwf_fn_getAppListElmRowId('CONTRACT_STATUS','CONTRACT_FINALIZED');
   declare @sTodayDate varchar(10) = format(getdate(), 'yyyy/MM/dd');
   declare @nBranchToBranchRowId int = dbo.rwf_fn_getAppListElmRowId('CONTRACT_GEOGRAPHY','BRANCH_TO_BRANCHES');

   -- not used right now as only one GC send from top as parameter, to process and search contract charges/rates
   declare @aGcRowIds table (row_id int primary key);    
   
   declare @aContracts table (row_id int primary key, self_contract bit);
   declare @aGcItemPackingTypes table (row_id_combination varchar(50));
   
   --declare @aGeoScopes table (cntr_row_id int, geo_scope_row_id int, mat_item2app_elm int, mat_pkg_type2app_elm int);   
   declare @aGeoScopes table (
         cntr_row_id int, geo_scope_row_id int, 
         item_type_row_id int, item_type_text varchar(100),
         packing_type_row_id int, packing_type_text varchar(100)
      );
   
   --print 'Debug 01 ' + FORMAT(getdate(), 'HH:mm:ss.fff');    
   
   -- Qry#1 - Filter/limit contrat geo scopes linked to passed GC item and packing types only
   insert into @aGcItemPackingTypes
      select concat(cast(coreqry.item_row_id as varchar),'-',cast(coreqry.pkg_row_id as varchar))
      from (
      select distinct 
         b.lr_items2app_elm as item_row_id, b.lr_pkg_type2app_elm as pkg_row_id
      from tbl_lr_details b, tbl_lr_head a
      where b.lr_details2lr_head = a.row_id
      and   a.row_id = cast(@sGcRowIds as int)
      --and   a.row_id in (select row_id from @aGcRowIds)
      ) coreqry;
   
   --select @nActiveRowId as ActiveRowId, @nContractTypeRowId as ContractTypeRowId, @nFinalizedRowId as FinalizedRowId, @sTodayDate as TodayDate;
   -- Qry#2 - limit geo scopes to activce self contracts
   if (@nPartyRowId > -1) 
      insert into @aContracts
         select distinct
            a.row_id, cast(0 as bit) as self_contract
         from tbl_cntr_head a, tbl_bus_cust b 
         where a.cntr_party2bus_cust = b.row_id 
         and   a.cntr_validstatus2app_elm = @nActiveRowId
         and   a.cntr_status2app_elm = @nFinalizedRowId
         and   a.cntr_type2app_elm = @nContractTypeRowId
         and  @sTodayDate between a.eff_dt and a.end_dt;
   else
      insert into @aContracts
         select distinct
            a.row_id, cast(isnull(self_contract, 0) as bit)
         from tbl_cntr_head a
         where a.cntr_validstatus2app_elm = @nActiveRowId
         and   a.cntr_status2app_elm = @nFinalizedRowId
         and   a.cntr_type2app_elm = @nContractTypeRowId
         and   isnull(self_contract, 0) = 1
         and  @sTodayDate between a.eff_dt and a.end_dt; 
   
   -- Qry#3 - Get geo scopes for logged in branch, item and packing types found on passed GC item details lines
   insert into  @aGeoScopes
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
      and   b.cntr_geo_type2app_elm = @nBranchToBranchRowId
      -- Pradeep 15-10-2024 any type will never come from GC item and packing type so any type contract geo scopes 
      -- will never get selected so removed this filter which is more coding optoimization then business logic
      --and   concat(cast(b.mat_item2app_elm as varchar),'-',cast(b.mat_pkg_type2app_elm as varchar)) in
      --      (select row_id_combination from @aGcItemPackingTypes);      

   --select @@rowcount as geo_scopes_count;
   --print 'Debug 02 ' + FORMAT(getdate(), 'HH:mm:ss.fff'); 
   
   -- Qry#4 - Get standard fields (from contract charges applicable to all 3 pages) linked to filtered geo scopes and charge tmpl
   select CoreQry.* from (
      select 
            b.row_id, a.geo_scope_row_id, right(c.chrg_code, 3) as chrg_code,
            a.item_type_row_id as ItemType_Code, a.item_type_text as ItemType_Text, 
            a.packing_type_row_id as PackingType_Code, a.packing_type_text as PackingType_Text,
            case 
               when (a.item_type_text <> 'ANY_ITEM') and (a.packing_type_text <> 'ANY_PCK') then 1
               when (a.item_type_text = 'ANY_ITEM') and (a.packing_type_text <> 'ANY_PCK') then 2
               when (a.item_type_text <> 'ANY_ITEM') and (a.packing_type_text = 'ANY_PCK') then 3
               when (a.item_type_text = 'ANY_ITEM') and (a.packing_type_text = 'ANY_PCK') then 4
            end as item_packing_condition,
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
         from @aGeoScopes a, tbl_cntr_charge_scope_details b, tbl_chrg_head c   
         where b.cntr_chrge_det2cntr_geo_scope = a.geo_scope_row_id
         and   b.chrg2chrg_head = c.row_id
         and   b.chrg2chrg_head in (
            select c.row_id
            from tbl_chrg_tmpl_def a, tbl_chrg_tmpl_det b, tbl_chrg_head c
            where b.chrg_tmpl_det2chrg_tmpl_def = a.row_id
            and   b.chrg_tmpl_det2chrg_head = c.row_id
            and   a.tml_id = 'LRCS')
      ) CoreQry       
      order by CoreQry.chrg_code, CoreQry.item_packing_condition, CoreQry.ChargeScopeTypeAsInt, CoreQry.input1;
      
      --print 'Debug 03 ' + FORMAT(getdate(), 'HH:mm:ss.fff'); 
Normal_Exit:

end;

go

/*
   exec lgt_sp_getDrsContractCharges @sGcRowIds = '271783628', @nLoginBranchRowId = 268436477, @nPartyRowId = -1; 
*/