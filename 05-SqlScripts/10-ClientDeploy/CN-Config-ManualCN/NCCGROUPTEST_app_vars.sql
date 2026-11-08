/* NCCGROUPTEST (WEBTRANS_NCCGROUPTEST) - CN page app variables: defaults, mandatory fields, "at least one item line".
   Same values as CTS, plus NCC numbering: NCC books on PREPRINTED stationery and every NCC LR
   number is typed, so a CN number is typed too: "IsManualCN": true starts a new CN in manual mode and
   "ManualCN" makes the typed number compulsory (toggle locked on, no auto-numbering).

   SET-OR-UPDATE: inserts each variable when missing, otherwise UPDATES it to the values below,
   so re-running this script always leaves exactly these values. Edit the two values here to
   change this client's configuration and run it again. Run with sqlcmd -I on WEBTRANS_NCCGROUPTEST.

   CN_default_Val_mob    JSON object, field key -> default. Dropdowns match option Code, Text or RefText;
                         lookups (branch, party, vehicle) take {"Code":"...","Text":"..."}.
   CN_mandatory_flds_mob JSON array of mandatory field keys; "ItemDetails" = at least one item line;
                         "ManualCN" = the CN number must be typed (no auto-numbering).
   Field keys: ToBranch, PayableBy, Consignor, CollectionArea (From Location), Consignee,
   DeliveryArea (To Location), Customer (Billing Party), VehicleNo, VehicleType, LrType (GC Type),
   CollectionType, DeliveryType, PaymentType (Billing Type), TransportMode, EwayBillNumber,
   PartNo, ItemDescription, PackingType, GeneralUnits, ItemQty, ItemActualWeight,
   ItemChargedWeight, InvoiceNo, InvoiceAmount, ItemDetails.
   (08-NG-Ionic-Project/WebTrans-App/src/app/domain/operations/CN/cnentry/cn-field-config.ts) */
set nocount on;

declare @sDefaults nvarchar(max) = N'{"IsManualCN":true,"PaymentType":"TBB","LrType":"SPECIALLOAD","CollectionType":"GODOWN","DeliveryType":"GODOWN","TransportMode":"SURFACE","PackingType":"Boxes","GeneralUnits":"KG"}';
declare @sMandatory nvarchar(max) = N'["ManualCN","ItemDetails","ToBranch","PayableBy","Consignor","CollectionArea","Consignee","DeliveryArea","Customer","LrType","CollectionType","DeliveryType","PaymentType","TransportMode","PartNo","ItemDescription","PackingType","GeneralUnits","ItemQty","ItemActualWeight"]';

if isjson(@sDefaults) = 0 or isjson(@sMandatory) = 0
begin
    raiserror('A value above is not valid JSON; nothing changed.', 16, 1);
    return;
end;

declare @nString int = (select e.row_id from tbl_app_list_elm e join tbl_app_list l on l.row_id = e.list_elm2app_list where l.list_ref = 'DATA_TYPES' and e.elm_ref = 'STRING');
declare @nGlobal int = (select e.row_id from tbl_app_list_elm e join tbl_app_list l on l.row_id = e.list_elm2app_list where l.list_ref = 'VARIABLE_SCOPE' and e.elm_ref = 'GLOBAL');
declare @nSystem int = (select e.row_id from tbl_app_list_elm e join tbl_app_list l on l.row_id = e.list_elm2app_list where l.list_ref = 'VARIABLE_TYPE' and e.elm_ref = 'SYSTEM_DEFINED');
if @nString is null or @nGlobal is null or @nSystem is null
begin
    raiserror('STRING / GLOBAL / SYSTEM_DEFINED app list elements not found; nothing changed.', 16, 1);
    return;
end;

begin tran;

-- CN_default_Val_mob
if exists (select 1 from tbl_app_config_var where var_name = 'CN_default_Val_mob')
begin
    update tbl_app_config_var set def_value = @sDefaults, updatedate = getdate()
    where var_name = 'CN_default_Val_mob';
    print 'updated CN_default_Val_mob';
end
else
begin
    insert into tbl_app_config_var (row_id, var_name, datatype, scope, var_type, def_value, datatypes2app_elm, scope2app_elm, var_type2app_elm, remark, createdate, updatedate, used_in_pgname)
    select isnull(max(row_id), 268435455) + 1, 'CN_default_Val_mob', 0, 0, 0, @sDefaults, @nString, @nGlobal, @nSystem,
           'Ionic CN page defaults: JSON {fieldKey: value}. A string matches a dropdown option by Code, Text or RefText; lookups take {"Code","Text"}.',
           getdate(), getdate(), 'CNEntry (mobile)'
    from tbl_app_config_var with (updlock, holdlock);
    print 'inserted CN_default_Val_mob';
end;

-- CN_mandatory_flds_mob
if exists (select 1 from tbl_app_config_var where var_name = 'CN_mandatory_flds_mob')
begin
    update tbl_app_config_var set def_value = @sMandatory, updatedate = getdate()
    where var_name = 'CN_mandatory_flds_mob';
    print 'updated CN_mandatory_flds_mob';
end
else
begin
    insert into tbl_app_config_var (row_id, var_name, datatype, scope, var_type, def_value, datatypes2app_elm, scope2app_elm, var_type2app_elm, remark, createdate, updatedate, used_in_pgname)
    select isnull(max(row_id), 268435455) + 1, 'CN_mandatory_flds_mob', 0, 0, 0, @sMandatory, @nString, @nGlobal, @nSystem,
           'Ionic CN page mandatory fields: JSON array of field keys ("ItemDetails" = at least one item line). Drives the red * and the save validation.',
           getdate(), getdate(), 'CNEntry (mobile)'
    from tbl_app_config_var with (updlock, holdlock);
    print 'inserted CN_mandatory_flds_mob';
end;

commit;

select var_name, def_value from tbl_app_config_var
where var_name in ('CN_default_Val_mob', 'CN_mandatory_flds_mob') order by var_name;
go

