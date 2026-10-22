import { ComponentFixture, TestBed } from '@angular/core/testing';

import { CreditInvoiceListComponent } from './CreditInvoiceList.component';

describe('CreditInvoiceListComponent', () => {
  let component: CreditInvoiceListComponent;
  let fixture: ComponentFixture<CreditInvoiceListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ CreditInvoiceListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(CreditInvoiceListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
