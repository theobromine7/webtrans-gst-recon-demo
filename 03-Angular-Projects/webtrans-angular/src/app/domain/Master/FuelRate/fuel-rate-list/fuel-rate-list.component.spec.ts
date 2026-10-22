import { ComponentFixture, TestBed } from '@angular/core/testing';

import { FuelRateListComponent } from './fuel-rate-list.component';

describe('FuelRateListComponent', () => {
  let component: FuelRateListComponent;
  let fixture: ComponentFixture<FuelRateListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ FuelRateListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(FuelRateListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
