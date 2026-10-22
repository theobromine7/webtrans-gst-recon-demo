import { ComponentFixture, TestBed } from '@angular/core/testing';

import { BillsubmissionentryComponent } from './billsubmissionentry.component';

describe('BillsubmissionentryComponent', () => {
  let component: BillsubmissionentryComponent;
  let fixture: ComponentFixture<BillsubmissionentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ BillsubmissionentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(BillsubmissionentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
