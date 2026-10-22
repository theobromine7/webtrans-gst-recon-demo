import { ComponentFixture, TestBed } from '@angular/core/testing';

import { JobCardPrintComponent } from './job-card-print.component';

describe('JobCardPrintComponent', () => {
  let component: JobCardPrintComponent;
  let fixture: ComponentFixture<JobCardPrintComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ JobCardPrintComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(JobCardPrintComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
