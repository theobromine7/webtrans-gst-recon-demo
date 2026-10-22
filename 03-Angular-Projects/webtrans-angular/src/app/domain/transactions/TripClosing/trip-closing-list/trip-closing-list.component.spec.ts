import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TripClosingListComponent } from './trip-closing-list.component';

describe('TripClosingListComponent', () => {
  let component: TripClosingListComponent;
  let fixture: ComponentFixture<TripClosingListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TripClosingListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TripClosingListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
