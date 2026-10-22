import { ComponentFixture, TestBed } from '@angular/core/testing';

import { VehicleuploadComponent } from './vehicleupload.component';

describe('VehicleuploadComponent', () => {
  let component: VehicleuploadComponent;
  let fixture: ComponentFixture<VehicleuploadComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ VehicleuploadComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(VehicleuploadComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
