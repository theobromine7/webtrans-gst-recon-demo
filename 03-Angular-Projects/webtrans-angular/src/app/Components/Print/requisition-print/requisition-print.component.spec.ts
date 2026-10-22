import { ComponentFixture, TestBed } from '@angular/core/testing';

import { RequisitionPrintComponent } from './requisition-print.component';

describe('RequisitionPrintComponent', () => {
  let component: RequisitionPrintComponent;
  let fixture: ComponentFixture<RequisitionPrintComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ RequisitionPrintComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(RequisitionPrintComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
