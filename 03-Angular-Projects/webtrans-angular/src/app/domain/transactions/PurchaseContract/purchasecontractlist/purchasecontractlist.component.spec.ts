import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PurchasecontractlistComponent } from './purchasecontractlist.component';

describe('PurchasecontractlistComponent', () => {
  let component: PurchasecontractlistComponent;
  let fixture: ComponentFixture<PurchasecontractlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PurchasecontractlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PurchasecontractlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
