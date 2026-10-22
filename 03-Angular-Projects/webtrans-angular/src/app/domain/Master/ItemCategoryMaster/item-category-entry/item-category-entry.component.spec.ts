import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ItemCategoryEntryComponent } from './item-category-entry.component';

describe('ItemCategoryEntryComponent', () => {
  let component: ItemCategoryEntryComponent;
  let fixture: ComponentFixture<ItemCategoryEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ItemCategoryEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ItemCategoryEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
