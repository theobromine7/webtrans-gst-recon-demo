import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TmsSubReports } from './TmsSubReports.component';

describe('TmsSubReports', () => {
  let component: TmsSubReports;
  let fixture: ComponentFixture<TmsSubReports>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TmsSubReports ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TmsSubReports);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
