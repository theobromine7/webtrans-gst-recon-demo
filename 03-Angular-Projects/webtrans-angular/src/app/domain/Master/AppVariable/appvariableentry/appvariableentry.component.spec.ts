import { ComponentFixture, TestBed } from '@angular/core/testing';

import { AppvariableentryComponent } from './appvariableentry.component';

describe('AppvariableentryComponent', () => {
  let component: AppvariableentryComponent;
  let fixture: ComponentFixture<AppvariableentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ AppvariableentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(AppvariableentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
