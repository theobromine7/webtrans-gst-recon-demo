import { ComponentFixture, TestBed } from '@angular/core/testing';

import { DriverentryComponent } from './driverentry.component';

describe('DriverentryComponent', () => {
  let component: DriverentryComponent;
  let fixture: ComponentFixture<DriverentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ DriverentryComponent ]
    })
    .compileComponents();
  });
  // <tr *ngFor="let vehDetail of oDataEntity.vehicleDocuments; let i = index"
	// 												[class.table-active]="i === editingIndex">
	// 													<ng-container
	// 														*ngIf="!oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(vehDetail)">
	// 														<td>
	// 															<a (click)="onEditVehDocument(i, vehDetail)"
	// 																class="action-icon-table action-btn-table"
	// 																style="display: inline-block; margin-right: 10px; vertical-align: middle;">
	// 																<i class="mdi mdi-pencil text-primary" style="cursor: pointer;"
	// 																	title="Edit" aria-hidden="true"></i>
	// 															</a>
	// 															<a><i (click)="onRemoveVehDocument(i)"
	// 																	class="mdi mdi-close-circle text-danger action-icon-table"
	// 																	title="Remove"></i></a>
	// 														</td>
	// 														<td>{{ vehDetail.DocType2AppList.Text }}</td>
	// 														<!-- <td>{{ vehDetail.DocPath}}</td> -->
	// 														<td>
	// 															<a (click)="openDocument(vehDetail.DocPath, vehDetail.FileName)">
	// 																{{ vehDetail.FileName }}
	// 															</a>
	// 														</td>
	// 														<td>{{ vehDetail.ValidFrom | date:'dd-MM-yyyy HH:mm' }}</td>
	// 														<td>{{ vehDetail.ValidUpto | date:'dd-MM-yyyy HH:mm' }}</td>
	// 														<td>{{ vehDetail.RenueAmt }}</td>
	// 													</ng-container>
	// 												</tr>

 
  beforeEach(() => {
    fixture = TestBed.createComponent(DriverentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
