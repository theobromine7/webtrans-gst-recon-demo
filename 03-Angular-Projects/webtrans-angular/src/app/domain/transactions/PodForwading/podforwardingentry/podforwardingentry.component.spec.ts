import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PodforwardingentryComponent } from './podforwardingentry.component';

describe('PodforwardingentryComponent', () => {
  let component: PodforwardingentryComponent;
  let fixture: ComponentFixture<PodforwardingentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PodforwardingentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PodforwardingentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
