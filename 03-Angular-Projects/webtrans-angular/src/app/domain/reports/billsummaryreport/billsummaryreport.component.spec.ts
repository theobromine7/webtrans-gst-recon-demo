import { ComponentFixture, TestBed } from '@angular/core/testing';

import { BillsummaryreportComponent } from './billsummaryreport.component';

describe('BillsummaryreportComponent', () => {
  let component: BillsummaryreportComponent;
  let fixture: ComponentFixture<BillsummaryreportComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ BillsummaryreportComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(BillsummaryreportComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
