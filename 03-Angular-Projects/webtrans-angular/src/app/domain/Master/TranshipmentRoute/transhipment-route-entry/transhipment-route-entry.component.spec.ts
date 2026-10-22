import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TranshipmentRouteEntryComponent } from './transhipment-route-entry.component';

describe('TranshipmentRouteEntryComponent', () => {
  let component: TranshipmentRouteEntryComponent;
  let fixture: ComponentFixture<TranshipmentRouteEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TranshipmentRouteEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TranshipmentRouteEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
