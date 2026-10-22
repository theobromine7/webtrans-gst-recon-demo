import { ComponentFixture, TestBed } from '@angular/core/testing';

import { FuelentryComponent } from './fuelentry.component';

describe('FuelentryComponent', () => {
  let component: FuelentryComponent;
  let fixture: ComponentFixture<FuelentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ FuelentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(FuelentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
