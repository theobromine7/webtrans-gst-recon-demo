import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ShipmentdataComponent } from './shipmentdata.component';

describe('ShipmentdataComponent', () => {
  let component: ShipmentdataComponent;
  let fixture: ComponentFixture<ShipmentdataComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ShipmentdataComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ShipmentdataComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
