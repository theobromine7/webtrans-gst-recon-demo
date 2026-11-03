import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ReceiptentryoldComponent } from './receiptentryold.component';

describe('ReceiptentryoldComponent', () => {
  let component: ReceiptentryoldComponent;
  let fixture: ComponentFixture<ReceiptentryoldComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ReceiptentryoldComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ReceiptentryoldComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
