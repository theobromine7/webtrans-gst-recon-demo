import { ComponentFixture, TestBed } from '@angular/core/testing';

import { FleetLhsentryComponent } from './fleetlhsentry.component';

describe('FleetLhsentryComponent', () => {
  let component: FleetLhsentryComponent;
  let fixture: ComponentFixture<FleetLhsentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ FleetLhsentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(FleetLhsentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
