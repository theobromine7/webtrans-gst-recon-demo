import { ComponentFixture, TestBed } from '@angular/core/testing';

import { CostCategoryViewListComponent } from './cost-category-view-list.component';

describe('CostCategoryViewListComponent', () => {
  let component: CostCategoryViewListComponent;
  let fixture: ComponentFixture<CostCategoryViewListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ CostCategoryViewListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(CostCategoryViewListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
