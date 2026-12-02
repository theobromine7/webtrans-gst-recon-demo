SET NOCOUNT ON;

DECLARE @LhsTemplate NVARCHAR(MAX) = N'<!doctype html>
<html><head><meta charset="utf-8"><title>LHS {{lhs_no}}</title>
<style>
@page { size: A4 portrait; margin: 5mm; }
* { box-sizing: border-box; }
body { margin: 0; color: #000; background: #fff; font-family: Tahoma, Arial, sans-serif; font-size: 8pt; }
.sheet { width: 196mm; margin: 0 auto; }
.company { border-top: 1px solid #000; text-align: center; padding-top: 2mm; }
.company h1 { margin: 0; font-size: 12pt; }
.company p { margin: 1mm 0; }
.meta { display:flex; justify-content:flex-end; gap:3mm; margin: 3mm 0 1mm; }
table { width: 100%; border-collapse: collapse; table-layout: fixed; }
th, td { border: 1px solid #b8b8b8; padding: 1.4mm 1.2mm; vertical-align: middle; }
th { font-weight: 700; }
.right { text-align: right; } .center { text-align: center; } .bold { font-weight: 700; }
.manifest th:nth-child(1) { width: 19%; } .manifest th:nth-child(2) { width: 14%; }
.manifest th:nth-child(3), .manifest th:nth-child(4) { width: 17%; }
.manifest th:nth-child(5), .manifest th:nth-child(6), .manifest th:nth-child(7) { width: 11%; }
.signatures { margin-top: 2mm; } .signatures td { height: 8mm; }
thead { display: table-header-group; } tr { break-inside: avoid; }
@media screen { body { padding: 5mm; } .sheet { box-shadow: 0 0 4px #aaa; padding: 3mm; } }
@media print { .sheet { width: auto; } }
</style></head><body><main class="sheet">
<header class="company">
  <h1>{{CompanyName}}</h1><p>{{Line1}}</p><p>{{Line2}}</p><p>website : {{WebAdderess}}</p>
  <p class="bold">Department : {{Deptname}}</p>
</header>
<div class="meta"><strong>Report Date</strong><span>{{now}}</span></div>
<table>
 <tr><th>Document :-</th><td class="bold">LHS</td><th>No :-</th><td class="bold">{{lhs_no}}</td><th>Date :-</th><td class="bold">{{LHSDate}}</td></tr>
 <tr><th>From :-</th><td>{{LHSFrBrName}}</td><th>To :-</th><td>{{LHSToBrName}}</td><th>Vehicle No :-</th><td>{{rto_no}}</td></tr>
 <tr><th>Veh. Nature :-</th><td>{{VehicleNature}}</td><th>Vendor Name :-</th><td>{{VendorName}}</td><th>Vehicle Type :-</th><td>{{VehicleType}}</td></tr>
</table>
<table class="manifest">
 <thead><tr><th>Manifest No</th><th>Date</th><th>FROM</th><th>TO</th><th>DKT COUNT</th><th>QTY</th><th>Weight</th></tr></thead>
 <tbody>
 {{#eachDistinct Result1 "gdm_id"}}
 <tr><td>{{gdm_id}}</td><td>{{date GDMDate}}</td><td>{{GDMFrBrName}}</td><td>{{GDMToBrName}}</td><td class="right">{{GDMGCCount_Unique}}</td><td class="right">{{GDMQTY_Unique}}</td><td class="right">{{GDMWt_Unique}}</td></tr>
 {{/eachDistinct}}
 <tr class="bold"><td>Total</td><td></td><td></td><td></td><td class="right">{{sumDistinct Result1 "gdm_id" "GDMGCCount_Unique"}}</td><td class="right">{{sumDistinct Result1 "gdm_id" "GDMQTY_Unique"}}</td><td class="right">{{sumDistinct Result1 "gdm_id" "GDMWt_Unique"}}</td></tr>
 </tbody>
</table>
<table>
 <tr><th>Details</th><th>Freight</th><th>Advance 1</th><th>Advance 2</th><th>Others</th><th>Balance</th><th>Paid By</th></tr>
 <tr><th>Amount</th><td class="right">{{sumWhen Result1 "chrg_code" "@FRT" "Chargehead_Unique"}}</td><td class="right">{{sumWhen Result1 "chrg_code" "@ADV" "Chargehead_Unique"}}</td><td></td><td class="right">{{sumWhen Result1 "chrg_code" "@OTH" "Chargehead_Unique"}}</td><td class="right">{{sumWhen Result1 "chrg_code" "@BAL" "Chargehead_Unique"}}</td><td></td></tr>
 <tr><th>Branch</th><td></td><td>{{LHSFrBrName}}</td><td></td><td></td><td></td><td></td></tr>
 <tr><th>Remarks</th><td colspan="6">{{remarks}}</td></tr>
</table>
<table class="signatures"><tr><td>{{driver_name}}</td><td>{{Username}}</td><td></td></tr><tr><th>Driver Name</th><th>Prepared By</th><th>Authorised By</th></tr></table>
</main></body></html>';

IF NOT EXISTS
(
    SELECT 1 FROM dbo.TBl_PRINT_CONFIGURATION
    WHERE component_id = 'LGT_LHS_PRINT' AND client_name = 'DEFAULT' AND branch_row_id IS NULL
)
BEGIN
    INSERT dbo.TBl_PRINT_CONFIGURATION
        (component_id, component_name, client_name, html_template, sp_used, active)
    VALUES
        ('LGT_LHS_PRINT', 'LHS Print', 'DEFAULT', @LhsTemplate, 'dbo.SP_LHSPrint', 1);
END;
GO
