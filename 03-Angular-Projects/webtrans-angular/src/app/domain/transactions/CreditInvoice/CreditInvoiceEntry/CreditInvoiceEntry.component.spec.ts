import { ComponentFixture, TestBed } from '@angular/core/testing';

import { CreditInvoiceEntryComponent } from './CreditInvoiceEntry.component';

describe('CreditInvoiceEntryComponent', () => {
  let component: CreditInvoiceEntryComponent;
  let fixture: ComponentFixture<CreditInvoiceEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ CreditInvoiceEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(CreditInvoiceEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
