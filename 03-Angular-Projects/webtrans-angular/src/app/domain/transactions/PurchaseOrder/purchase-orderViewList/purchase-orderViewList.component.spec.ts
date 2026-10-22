import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PurchaseOrderViewListComponent } from './purchase-orderViewList.component';

describe('PurchaseOrderViewListComponent', () => {
  let component: PurchaseOrderViewListComponent;
  let fixture: ComponentFixture<PurchaseOrderViewListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PurchaseOrderViewListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PurchaseOrderViewListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
