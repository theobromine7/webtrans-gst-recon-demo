import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PodsubmissionentryComponent } from './podsubmissionentry.component';

describe('PodsubmissionentryComponent', () => {
  let component: PodsubmissionentryComponent;
  let fixture: ComponentFixture<PodsubmissionentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PodsubmissionentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PodsubmissionentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
