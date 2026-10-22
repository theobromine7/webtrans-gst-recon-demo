import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PayableoutstandingComponent } from './payableoutstanding.component';

describe('PayableoutstandingComponent', () => {
  let component: PayableoutstandingComponent;
  let fixture: ComponentFixture<PayableoutstandingComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PayableoutstandingComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PayableoutstandingComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
