import { ComponentFixture, TestBed } from '@angular/core/testing';

import { DistanceentryComponent } from './distanceentry.component';

describe('DistanceentryComponent', () => {
  let component: DistanceentryComponent;
  let fixture: ComponentFixture<DistanceentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ DistanceentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(DistanceentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
