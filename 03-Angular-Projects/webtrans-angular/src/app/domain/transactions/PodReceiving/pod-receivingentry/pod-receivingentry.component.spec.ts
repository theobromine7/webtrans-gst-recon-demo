import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PodReceivingentryComponent } from './pod-receivingentry.component';

describe('PodReceivingentryComponent', () => {
  let component: PodReceivingentryComponent;
  let fixture: ComponentFixture<PodReceivingentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PodReceivingentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PodReceivingentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
