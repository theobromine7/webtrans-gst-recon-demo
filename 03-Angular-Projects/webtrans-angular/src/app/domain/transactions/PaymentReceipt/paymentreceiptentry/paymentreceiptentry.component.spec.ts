import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PaymentreceiptentryComponent } from './paymentreceiptentry.component';

describe('PaymentreceiptentryComponent', () => {
  let component: PaymentreceiptentryComponent;
  let fixture: ComponentFixture<PaymentreceiptentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PaymentreceiptentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PaymentreceiptentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
