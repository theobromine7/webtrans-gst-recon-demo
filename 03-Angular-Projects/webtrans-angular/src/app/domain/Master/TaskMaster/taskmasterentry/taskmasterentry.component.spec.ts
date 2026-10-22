import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TaskmasterentryComponent } from './taskmasterentry.component';

describe('TaskmasterentryComponent', () => {
  let component: TaskmasterentryComponent;
  let fixture: ComponentFixture<TaskmasterentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TaskmasterentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TaskmasterentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
