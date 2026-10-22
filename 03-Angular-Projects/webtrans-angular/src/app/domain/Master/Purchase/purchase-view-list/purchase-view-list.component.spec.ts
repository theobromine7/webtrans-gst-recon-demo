import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PurchaseViewListComponent } from './purchase-view-list.component';

describe('PurchaseViewListComponent', () => {
  let component: PurchaseViewListComponent;
  let fixture: ComponentFixture<PurchaseViewListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PurchaseViewListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PurchaseViewListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
