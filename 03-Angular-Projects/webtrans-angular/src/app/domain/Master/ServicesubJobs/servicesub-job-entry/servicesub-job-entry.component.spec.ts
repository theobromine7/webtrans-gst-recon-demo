import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ServicesubJobEntryComponent } from './servicesub-job-entry.component';

describe('ServicesubJobEntryComponent', () => {
  let component: ServicesubJobEntryComponent;
  let fixture: ComponentFixture<ServicesubJobEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ServicesubJobEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ServicesubJobEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
