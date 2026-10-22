import { ComponentFixture, TestBed } from '@angular/core/testing';

import { JobSubTypeEntryComponent } from './job-sub-type-entry.component';

describe('JobSubTypeEntryComponent', () => {
  let component: JobSubTypeEntryComponent;
  let fixture: ComponentFixture<JobSubTypeEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ JobSubTypeEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(JobSubTypeEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
