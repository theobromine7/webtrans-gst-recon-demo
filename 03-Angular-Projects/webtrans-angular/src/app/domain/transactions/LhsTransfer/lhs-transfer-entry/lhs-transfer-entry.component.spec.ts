import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LhsTransferEntryComponent } from './lhs-transfer-entry.component';

describe('LhsTransferEntryComponent', () => {
  let component: LhsTransferEntryComponent;
  let fixture: ComponentFixture<LhsTransferEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LhsTransferEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LhsTransferEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});

// <div>
// 													<label #LhsType for='StockTransferType' class="form-label">Lhs Type</label>
// 													<select tabindex='1' id='StockTransferType' name='StockTransferType'
// 														class="form-select inputs"
// 														[disabled]="processStockTransferEnableDisableDataMatrix('StockTransferType')"
// 														[(ngModel)]="oLhsDataEntity.lhsHead.LoadType.Code">
// 														<option *ngFor="let oOption of oAppDataLists.GDM_TYPE" [value]="oOption.Code">
// 															{{oOption.Text}}
// 														</option>
// 			
// 
// 
// 	<ng-container *ngFor="let oLhsAdvance of oDataEntity.branchVasuliAdvances" let i = index>
															
<tr *ngIf="!oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oLhsAdvance)">
<!-- <td width="3%">
  <span *ngIf="oLhsAdvance.AdvanceIndexNo == nLhsAdvanceActiveRecord; then thenBlock else elseBlock"></span>
  <ng-template #thenBlock><i class="mdi mdi-pencil text-primary action-icon-table" aria-hidden="true"></i></ng-template>
  <ng-template #elseBlock><i class="mdi mdi-pencil" style="cursor: pointer;" title="Edit" aria-hidden="true"></i></ng-template>
</td> -->
<td width="6%">
  <span *ngIf="i ==  indexOf(oLhsAdvance) ; then thenBlock else elseBlock"></span>
 
  <ng-template #thenBlock>
    
    <i class="mdi mdi-pencil text-primary action-icon-table" aria-hidden="true"></i>
    
    <a>
     <i (click)="onRemoveAdv(i)" 
       class="mdi mdi-close-circle text-danger action-icon-table" 
       title="Remove"></i>
    </a>
  </ng-template>
 
  <ng-template #elseBlock>
    
    <i class="mdi mdi-pencil" 
      style="cursor: pointer;" 
      title="Edit" 
      aria-hidden="true"></i>
  
    <a>
     <i (click)="onRemoveAdv(oLhsAdvance.AdvanceIndexNo)" 
       class="mdi mdi-close-circle text-danger action-icon-table" 
       title="Remove"></i>
    </a>
  </ng-template>
 </td>
 
<td>{{oLhsAdvance.AdvanceIndexNo+1}}</td>
<td>{{oLhsAdvance.Amount | number: '1.2-2'}}</td>
<td>{{oLhsAdvance.PayMode.Text}}</td>
<td>{{oLhsAdvance.PayDate.EntryValue}}</td>
<td>{{oLhsAdvance.PayableAtBranch.Text}}</td>
<td>{{oLhsAdvance.ChequeOrTransactionId}}</td>
<td>{{oLhsAdvance.Remark}}</td>

</tr>
</ng-container>										</select>

// <--[ngValue]="oAdvanceActiveFormData.Amount | number: '1.2-2'"-->													
// 
// <label #VehicleVendor for='VehicleVendor'
// 														class="combo-dialog-label form-label">Vehicle
// 														Vendor</label>
// 													<input tabindex='5' data-xcombo='SelectCommonVehicleVendor'
// 														class="form-control inputs" id='VehicleVendor' name='VehicleVendor'
// 														type='text' [(ngModel)]="oLhsDataEntity.lhsHead.VehicleVendor.Text">

// 													<label #DriverName for='DriverName' class="form-label">Driver Name</label>
// 													<input maxlength='50' tabindex='9' class="form-control inputs" id='DriverName'
// 														name='DriverName' type='text' [(ngModel)]="oLhsDataEntity.lhsHead.DriverName">

// 													<label #BalancePayableAtBranch for='BalancePayableAtBranch'
// 														class="combo-dialog-label form-label">Balance Payable At</label>
// 													<input tabindex='13' data-xcombo='SelectGenericNonLoginBranch1'
// 														class="form-control inputs" id='BalancePayableAtBranch'
// 														name='BalancePayableAtBranch' type='text'
// 														[(ngModel)]="oLhsDataEntity.lhsHead.BalancePayableAtBranch.Text">
// 												</div>
// 												<div>
// 													<label #FinalBranch for='FinalBranch' class="combo-dialog-label form-label">Final
// 														Branch</label>
// 													<input tabindex='2' data-xcombo='SelectGdmToBranch' class="form-control inputs"
// 														id='FinalBranch' name='FinalBranch' type='text'
// 														[disabled]="processStockTransferEnableDisableDataMatrix('FinalBranch')"
// 														[(ngModel)]="oLhsDataEntity.lhsHead.FinalBranch.Text">

// 													<label #VehicleType for='VehicleType'
// 														class="combo-dialog-label form-label">Vehicle
// 														Type</label>
// 													<input tabindex='6' data-xcombo='SelectCommonVehicleType'
// 														class="form-control inputs" id='VehicleType' name='VehicleType' type='text'
// 														[(ngModel)]="oLhsDataEntity.lhsHead.VehicleType.Text" disabled>

// 													<label #DriverCellNo for='DriverCellNo'
// 														class="combo-dialog-label form-label">Driver
// 														Cell No</label>
// 													<input maxlength='15' tabindex='10' class="form-control inputs" id='DriverCellNo'
// 														name='DriverCellNo' type='text'
// 														[(ngModel)]="oLhsDataEntity.lhsHead.DriverCellNo">

// 													<label #LhsWeight for='LhsWeight' class="form-label">Weight</label>
// 													<input tabindex='14' class="form-control inputs rwf-align-number" id='LhsWeight'
// 														name='LhsWeight' min='0' type='number'
// 														[(ngModel)]="oLhsDataEntity.lhsHead.LhsWeight" disabled>
// 												</div>
// 												<div>
// 													<label #DestinationCity for='DestinationCity'
// 														class="combo-dialog-label form-label">Destination City</label>
// 													<input tabindex='3' data-xcombo='SelectGdmToCity' class="form-control inputs"
// 														id='DestinationCity' name='DestinationCity' type='text'
// 														[(ngModel)]="oLhsDataEntity.lhsHead.DestinationCity.Text"
// 														[disabled]="processStockTransferEnableDisableDataMatrix('DestinationCity')">

// 													<label #VehicleNature for='VehicleNature' class="form-label">Vehicle
// 														Nature</label>
// 													<select tabindex='7' id='VehicleNature' name='VehicleNature'
// 														class="form-select inputs"
// 														[(ngModel)]="oLhsDataEntity.lhsHead.VehicleNature.Code" disabled>
// 														<option *ngFor="let oOption of oAppDataLists.VEHICLE_OWNER_TYPE"
// 															[value]="oOption.Code">
// 															{{oOption.Text}}
// 														</option>
// 													</select>

// 													<label #Diesel for='Diesel' class="combo-dialog-label form-label">Diesel</label>
// 													<input tabindex='11' class="form-control inputs rwf-align-number" id='Diesel'
// 														name='Diesel' min='0' type='number'
// 														[(ngModel)]="oLhsDataEntity.lhsHead.Diesel">

// 													<label #DemandAmount for='DemandAmount' class="form-label">Demand Amount</label>
// 													<input tabindex='15' class="form-control inputs rwf-align-number"
// 														id='DemandAmount' name='DemandAmount' min='0' type='number'
// 														[(ngModel)]="oLhsDataEntity.lhsHead.DemandAmount"
// 														[disabled]="processStockTransferEnableDisableDataMatrix('DemandAmount')">
// 												</div>
// 												<div>
// 													<label #VehicleRtoNo for='VehicleRtoNo'
// 														class="combo-dialog-label form-label">Vehicle
// 														No</label>
// 													<input tabindex='4' data-xcombo='SelectLhsVehicleWithVendorTds'
// 														class="form-control inputs" id='VehicleRtoNo' name='VehicleRtoNo' type='text'
// 														[disabled]="isChargeInputDisabled('oLhsDataEntity.lhsCharges')"
// 														[(ngModel)]="oLhsDataEntity.lhsHead.VehicleRtoNo.Text">

// 													<label #VehicleCellNo for='VehicleCellNo'
// 														class="combo-dialog-label form-label">Vehicle
// 														Cell No</label>
// 													<input maxlength='15' tabindex='8' class="form-control inputs" id='VehicleCellNo'
// 														name='VehicleCellNo' type='text'
// 														[(ngModel)]="oLhsDataEntity.lhsHead.VehicleCellNo">

// 													<label #PetrolPumpVendor for='PetrolPumpVendor'
// 														class="combo-dialog-label form-label">Petrol Pump Vendor</label>
// 													<input tabindex='12' data-xcombo='SelectCommonOtherVendor' class="form-control"
// 														id='PetrolPumpVendor' name='PetrolPumpVendor' type='text'
// 														[(ngModel)]="oLhsDataEntity.lhsHead.PetrolPumpVendor.Text"
// 														[disabled]="processStockTransferEnableDisableDataMatrix('PetrolPumpVendor')">

// 													<label #Remark for='Remarks' class="form-label">Remarks</label>
// 													<input maxlength='200' tabindex='16' class="form-control" id='Remarks'
// 														name='Remarks' [(ngModel)]="oLhsDataEntity.lhsHead.Remarks">
// 												</div>
// 											</div>
// 											<div class="d-flex flex-wrap mt-4 lhs-demand-band">
// 												<div class="d-flex read-only-image me-4">
// 													<img src="assets/images/icons/rupee.png" width="22px"
// 														alt="dkt-count-icon" /><strong>Approved Demand Amount:</strong>
// 													<div><span class="">{{oLhsDataEntity.lhsHead.ApprovedDemandAmount | number:
// 															'1.2-2'}}</span></div>
// 												</div>
// 												<div class="d-flex read-only-image me-4">
// 													<img src="assets/images/icons/status-1.png" width="22px"
// 														alt="Status Icon" /><strong>Approval Status:</strong>
// 													<div><span class="">{{oLhsDataEntity.lhsHead.DemandStatus.Text}}</span></div>
// 												</div>
// 												<div class="d-flex read-only-image me-4">
// 													<img src="assets/images/icons/calendar.png" width="22px"
// 														alt="Doc Date Icon" /><strong>Approved Date:</strong>
// 													<div><span class="">{{oLhsDataEntity.lhsHead.DemandApprovedDate}}</span></div>
// 												</div>
// 												<div class="d-flex read-only-image me-4">
// 													<img src="assets/images/icons/user.png" width="22px"
// 														alt="dkt-count-icon" /><strong>Approved By:</strong>
// 													<div><span class="">{{oLhsDataEntity.lhsHead.DemandApprovedBy.Text}}</span></div>
// 												</div>
// 											</div>
