import { ComponentFixture, TestBed } from '@angular/core/testing';

import { DockateCostingReportComponent } from './dockate-costing-report.component';

describe('DockateCostingReportComponent', () => {
  let component: DockateCostingReportComponent;
  let fixture: ComponentFixture<DockateCostingReportComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ DockateCostingReportComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(DockateCostingReportComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
