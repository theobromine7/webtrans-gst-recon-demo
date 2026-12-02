/* JAILAXMI (WEBTRANS_JAILAXMIANGULAR) - CN page app variables: defaults.

   SET-OR-UPDATE: inserts the variable when missing, otherwise UPDATES it to the value below,
   so re-running this script always leaves exactly this value. Edit the value here to change
   this client's configuration and run it again. Run with sqlcmd -I on WEBTRANS_JAILAXMIANGULAR.

   CN_default_Val_mob    JSON object, field key -> default. Dropdowns match option Code, Text or RefText;
                         lookups (branch, party, vehicle) take {"Code":"...","Text":"..."}.
   Field keys: ToBranch, PayableBy, Consignor, CollectionArea (From Location), Consignee,
   DeliveryArea (To Location), Customer (Billing Party), VehicleNo, VehicleType, LrType (GC Type),
   CollectionType, DeliveryType, PaymentType (Billing Type), TransportMode, EwayBillNumber,
   PartNo, ItemDescription, PackingType, GeneralUnits, ItemQty, ItemActualWeight,
   ItemChargedWeight, InvoiceNo, InvoiceAmount.
   (08-NG-Ionic-Project/WebTrans-App/src/app/domain/operations/CN/cnentry/cn-field-config.ts)

   The five values below are this client's elm_ref values in WEBTRANS_JAILAXMIANGULAR:
     LrType         P-_PART_LOAD     (shown as "P-PARTLOAD")
     CollectionType LOCAL_COLLECTION (shown as "LOCAL COLLECTION")
     DeliveryType   LOCAL_DELIVERY   (shown as "LOCAL DELIVERY")
     PaymentType    TBB
     TransportMode  SURFACE

   CN_mandatory_flds_mob is deliberately not set here: with no row the page uses
   CN_FALLBACK_MANDATORY, which is what this client is running on today. */
set nocount on;

declare @sDefaults nvarchar(max) = N'{"LrType":"P-_PART_LOAD","CollectionType":"LOCAL_COLLECTION","DeliveryType":"LOCAL_DELIVERY","PaymentType":"TBB","TransportMode":"SURFACE"}';

if isjson(@sDefaults) = 0
begin
    raiserror('The value above is not valid JSON; nothing changed.', 16, 1);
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

commit;

select var_name, def_value from tbl_app_config_var where var_name = 'CN_default_Val_mob';
go
