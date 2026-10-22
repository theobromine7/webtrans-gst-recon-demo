import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ItemCategoryViewListComponent } from './item-category-view-list.component';

describe('ItemCategoryViewListComponent', () => {
  let component: ItemCategoryViewListComponent;
  let fixture: ComponentFixture<ItemCategoryViewListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ItemCategoryViewListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ItemCategoryViewListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
