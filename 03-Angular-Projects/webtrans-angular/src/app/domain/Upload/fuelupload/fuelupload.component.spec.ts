import { ComponentFixture, TestBed } from '@angular/core/testing';

import { FueluploadComponent } from './fuelupload.component';

describe('FueluploadComponent', () => {
  let component: FueluploadComponent;
  let fixture: ComponentFixture<FueluploadComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ FueluploadComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(FueluploadComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
