import { ComponentFixture, TestBed } from '@angular/core/testing';

import { MonthlyviewreportComponent } from './monthlyviewreport.component';

describe('MonthlyviewreportComponent', () => {
  let component: MonthlyviewreportComponent;
  let fixture: ComponentFixture<MonthlyviewreportComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ MonthlyviewreportComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(MonthlyviewreportComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
