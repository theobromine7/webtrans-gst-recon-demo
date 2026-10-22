import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ShipmenttrendComponent } from './shipmenttrend.component';

describe('ShipmenttrendComponent', () => {
  let component: ShipmenttrendComponent;
  let fixture: ComponentFixture<ShipmenttrendComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ShipmenttrendComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ShipmenttrendComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
