import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LrPrintComponent } from './lr-print.component';

describe('LrPrintComponent', () => {
  let component: LrPrintComponent;
  let fixture: ComponentFixture<LrPrintComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LrPrintComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LrPrintComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
