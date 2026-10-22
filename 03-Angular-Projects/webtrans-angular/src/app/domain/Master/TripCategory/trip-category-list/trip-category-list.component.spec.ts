import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TripCategoryListComponent } from './trip-category-list.component';

describe('TripCategoryListComponent', () => {
  let component: TripCategoryListComponent;
  let fixture: ComponentFixture<TripCategoryListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TripCategoryListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TripCategoryListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
