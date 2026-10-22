import { ComponentFixture, TestBed } from '@angular/core/testing';

import { RouteUtilityEntryComponent } from './route-utility-entry.component';

describe('RouteUtilityEntryComponent', () => {
  let component: RouteUtilityEntryComponent;
  let fixture: ComponentFixture<RouteUtilityEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ RouteUtilityEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(RouteUtilityEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
