import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PaymentreceiptviewlistComponent } from './paymentreceiptviewlist.component';

describe('PaymentreceiptviewlistComponent', () => {
  let component: PaymentreceiptviewlistComponent;
  let fixture: ComponentFixture<PaymentreceiptviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PaymentreceiptviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PaymentreceiptviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
