import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TripCategoryEntryComponent } from './trip-category-entry.component';

describe('TripCategoryEntryComponent', () => {
  let component: TripCategoryEntryComponent;
  let fixture: ComponentFixture<TripCategoryEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TripCategoryEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TripCategoryEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
