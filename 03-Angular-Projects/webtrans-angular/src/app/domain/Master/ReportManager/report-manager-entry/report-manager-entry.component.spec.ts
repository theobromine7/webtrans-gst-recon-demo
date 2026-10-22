import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ReportManagerEntryComponent } from './report-manager-entry.component';

describe('ReportManagerEntryComponent', () => {
  let component: ReportManagerEntryComponent;
  let fixture: ComponentFixture<ReportManagerEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ReportManagerEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ReportManagerEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
