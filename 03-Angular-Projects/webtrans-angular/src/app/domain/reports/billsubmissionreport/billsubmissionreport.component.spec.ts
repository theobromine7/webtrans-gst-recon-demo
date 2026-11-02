import { ComponentFixture, TestBed } from '@angular/core/testing';

import { BillsubmissionreportComponent } from './billsubmissionreport.component';

describe('BillsubmissionreportComponent', () => {
  let component: BillsubmissionreportComponent;
  let fixture: ComponentFixture<BillsubmissionreportComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ BillsubmissionreportComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(BillsubmissionreportComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
