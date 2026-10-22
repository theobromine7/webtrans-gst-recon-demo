import { ComponentFixture, TestBed } from '@angular/core/testing';

import { FleetlhsviewlistComponent } from './fleetlhsviewlist.component';

describe('FleetlhsviewlistComponent', () => {
  let component: FleetlhsviewlistComponent;
  let fixture: ComponentFixture<FleetlhsviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ FleetlhsviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(FleetlhsviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
