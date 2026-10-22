import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TaskmasterlistComponent } from './taskmasterlist.component';

describe('TaskmasterlistComponent', () => {
  let component: TaskmasterlistComponent;
  let fixture: ComponentFixture<TaskmasterlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TaskmasterlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TaskmasterlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
