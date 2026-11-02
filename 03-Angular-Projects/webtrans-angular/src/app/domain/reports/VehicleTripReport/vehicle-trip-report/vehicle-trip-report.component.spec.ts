import { ComponentFixture, TestBed } from '@angular/core/testing';

import { VehicleTripReportComponent } from './vehicle-trip-report.component';

describe('VehicleTripReportComponent', () => {
  let component: VehicleTripReportComponent;
  let fixture: ComponentFixture<VehicleTripReportComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ VehicleTripReportComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(VehicleTripReportComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
