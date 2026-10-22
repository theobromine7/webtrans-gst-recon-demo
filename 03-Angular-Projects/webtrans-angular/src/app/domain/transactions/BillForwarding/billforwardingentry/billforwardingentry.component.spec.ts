import { ComponentFixture, TestBed } from '@angular/core/testing';

import { BillforwardingentryComponent } from './billforwardingentry.component';

describe('BillforwardingentryComponent', () => {
  let component: BillforwardingentryComponent;
  let fixture: ComponentFixture<BillforwardingentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ BillforwardingentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(BillforwardingentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
