import { ComponentFixture, TestBed } from '@angular/core/testing';

import { FuelRateEntryComponent } from './fuel-rate-entry.component';

describe('FuelRateEntryComponent', () => {
  let component: FuelRateEntryComponent;
  let fixture: ComponentFixture<FuelRateEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ FuelRateEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(FuelRateEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
