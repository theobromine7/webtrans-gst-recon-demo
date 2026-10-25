import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PayableoutstandingBDComponent } from './payableoutstanding-bd.component';

describe('PayableoutstandingBDComponent', () => {
  let component: PayableoutstandingBDComponent;
  let fixture: ComponentFixture<PayableoutstandingBDComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PayableoutstandingBDComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PayableoutstandingBDComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
