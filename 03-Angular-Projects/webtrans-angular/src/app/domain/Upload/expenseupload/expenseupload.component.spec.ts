import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ExpenseuploadComponent } from './expenseupload.component';

describe('ExpenseuploadComponent', () => {
  let component: ExpenseuploadComponent;
  let fixture: ComponentFixture<ExpenseuploadComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ExpenseuploadComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ExpenseuploadComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
