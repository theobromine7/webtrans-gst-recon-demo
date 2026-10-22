import { ComponentFixture, TestBed } from '@angular/core/testing';

import { BillreceivingentryComponent } from './billreceivingentry.component';

describe('BillreceivingentryComponent', () => {
  let component: BillreceivingentryComponent;
  let fixture: ComponentFixture<BillreceivingentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ BillreceivingentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(BillreceivingentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
