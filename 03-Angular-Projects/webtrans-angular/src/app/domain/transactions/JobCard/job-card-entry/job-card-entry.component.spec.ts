import { ComponentFixture, TestBed } from '@angular/core/testing';

import { JobCardEntryComponent } from './job-card-entry.component';

describe('JobCardEntryComponent', () => {
  let component: JobCardEntryComponent;
  let fixture: ComponentFixture<JobCardEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ JobCardEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(JobCardEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
