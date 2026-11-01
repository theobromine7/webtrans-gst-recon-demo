import { ComponentFixture, TestBed } from '@angular/core/testing';

import { BillsubmissionregisterreportComponent } from './billsubmissionregisterreport.component';

describe('BillsubmissionregisterreportComponent', () => {
  let component: BillsubmissionregisterreportComponent;
  let fixture: ComponentFixture<BillsubmissionregisterreportComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ BillsubmissionregisterreportComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(BillsubmissionregisterreportComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
