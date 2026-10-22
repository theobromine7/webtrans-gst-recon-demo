import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ReceivableoutstandingReportComponent } from './receivableoutstanding-report.component';

describe('ReceivableoutstandingReportComponent', () => {
  let component: ReceivableoutstandingReportComponent;
  let fixture: ComponentFixture<ReceivableoutstandingReportComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ReceivableoutstandingReportComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ReceivableoutstandingReportComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
