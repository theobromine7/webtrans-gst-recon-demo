import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LrdashboardreportComponent } from './lrdashboardreport.component';

describe('LrdashboardreportComponent', () => {
  let component: LrdashboardreportComponent;
  let fixture: ComponentFixture<LrdashboardreportComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LrdashboardreportComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LrdashboardreportComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
