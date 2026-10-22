import { ComponentFixture, TestBed } from '@angular/core/testing';

import { VechiletatentryComponent } from './vechiletatentry.component';

describe('VechiletatentryComponent', () => {
  let component: VechiletatentryComponent;
  let fixture: ComponentFixture<VechiletatentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ VechiletatentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(VechiletatentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
