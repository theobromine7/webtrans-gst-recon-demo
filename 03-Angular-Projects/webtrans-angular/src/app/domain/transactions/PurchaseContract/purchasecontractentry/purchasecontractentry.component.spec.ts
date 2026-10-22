import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PurchasecontractentryComponent } from './purchasecontractentry.component';

describe('PurchasecontractentryComponent', () => {
  let component: PurchasecontractentryComponent;
  let fixture: ComponentFixture<PurchasecontractentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PurchasecontractentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PurchasecontractentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
