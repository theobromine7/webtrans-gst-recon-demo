import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PaymentlistoldComponent } from './paymentlistold.component';

describe('PaymentlistoldComponent', () => {
  let component: PaymentlistoldComponent;
  let fixture: ComponentFixture<PaymentlistoldComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PaymentlistoldComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PaymentlistoldComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
