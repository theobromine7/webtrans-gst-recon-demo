import { ComponentFixture, TestBed } from '@angular/core/testing';

import { WorkOrderEntryComponent } from './work-order-entry.component';

describe('WorkOrderEntryComponent', () => {
  let component: WorkOrderEntryComponent;
  let fixture: ComponentFixture<WorkOrderEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ WorkOrderEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(WorkOrderEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
