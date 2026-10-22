import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LocalRouteEntryComponent } from './local-route-entry.component';

describe('LocalRouteEntryComponent', () => {
  let component: LocalRouteEntryComponent;
  let fixture: ComponentFixture<LocalRouteEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LocalRouteEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LocalRouteEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
