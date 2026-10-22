import { ComponentFixture, TestBed } from '@angular/core/testing';

import { HDFCEnetReportComponent } from './hdfc-enet-report.component';

describe('HDFCEnetReportComponent', () => {
  let component: HDFCEnetReportComponent;
  let fixture: ComponentFixture<HDFCEnetReportComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ HDFCEnetReportComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(HDFCEnetReportComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
