import { ComponentFixture, TestBed } from '@angular/core/testing';
import { PaymentreportPage } from './paymentreport.page';

describe('PaymentreportPage', () => {
  let component: PaymentreportPage;
  let fixture: ComponentFixture<PaymentreportPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(PaymentreportPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
