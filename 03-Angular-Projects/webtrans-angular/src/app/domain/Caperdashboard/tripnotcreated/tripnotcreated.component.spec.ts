import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TripnotcreatedComponent } from './tripnotcreated.component';

describe('TripnotcreatedComponent', () => {
  let component: TripnotcreatedComponent;
  let fixture: ComponentFixture<TripnotcreatedComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TripnotcreatedComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TripnotcreatedComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
