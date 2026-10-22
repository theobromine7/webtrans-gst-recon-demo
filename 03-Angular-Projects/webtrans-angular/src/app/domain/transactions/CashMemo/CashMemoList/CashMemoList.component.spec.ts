import { ComponentFixture, TestBed } from '@angular/core/testing';

import { CashInvoiceListComponent } from './cash-invoice-list.component';

describe('CashInvoiceListComponent', () => {
  let component: CashInvoiceListComponent;
  let fixture: ComponentFixture<CashInvoiceListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ CashInvoiceListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(CashInvoiceListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
