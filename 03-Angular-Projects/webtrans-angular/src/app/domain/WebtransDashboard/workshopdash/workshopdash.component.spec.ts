import { ComponentFixture, TestBed } from '@angular/core/testing';

import { WorkshopdashComponent } from './workshopdash.component';

describe('WorkshopdashComponent', () => {
  let component: WorkshopdashComponent;
  let fixture: ComponentFixture<WorkshopdashComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ WorkshopdashComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(WorkshopdashComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
