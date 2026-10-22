import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TripClosingentryComponent } from './trip-closing-entry.component';

describe('TripClosingEntryComponent', () => {
  let component: TripClosingentryComponent;
  let fixture: ComponentFixture<TripClosingentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TripClosingentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TripClosingentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});



