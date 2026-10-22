import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PendingGcforBillingComponent } from './pending-gcfor-billing.component';

describe('PendingGcforBillingComponent', () => {
  let component: PendingGcforBillingComponent;
  let fixture: ComponentFixture<PendingGcforBillingComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PendingGcforBillingComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PendingGcforBillingComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
