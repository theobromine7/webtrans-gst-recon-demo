import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ReceiptentryComponent } from './receiptentry.component';

describe('ReceiptentryComponent', () => {
  let component: ReceiptentryComponent;
  let fixture: ComponentFixture<ReceiptentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ReceiptentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ReceiptentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
