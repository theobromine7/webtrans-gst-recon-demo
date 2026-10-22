import { ComponentFixture, TestBed } from '@angular/core/testing';

import { GeneralLedgerReportComponentComponent } from './general-ledger-report-component.component';

describe('GeneralLedgerReportComponentComponent', () => {
  let component: GeneralLedgerReportComponentComponent;
  let fixture: ComponentFixture<GeneralLedgerReportComponentComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ GeneralLedgerReportComponentComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(GeneralLedgerReportComponentComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
