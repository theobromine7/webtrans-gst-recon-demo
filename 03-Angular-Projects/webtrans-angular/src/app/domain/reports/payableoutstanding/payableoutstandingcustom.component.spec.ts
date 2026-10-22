import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PayableoutstandingcustomComponent } from './payableoutstandingcustom.component';

describe('PayableoutstandingcustomComponent', () => {
  let component: PayableoutstandingcustomComponent;
  let fixture: ComponentFixture<PayableoutstandingcustomComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PayableoutstandingcustomComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PayableoutstandingcustomComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
