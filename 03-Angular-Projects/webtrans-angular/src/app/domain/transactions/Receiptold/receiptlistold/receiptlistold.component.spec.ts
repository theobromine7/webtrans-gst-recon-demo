import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ReceiptlistoldComponent } from './receiptlistold.component';

describe('ReceiptlistoldComponent', () => {
  let component: ReceiptlistoldComponent;
  let fixture: ComponentFixture<ReceiptlistoldComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ReceiptlistoldComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ReceiptlistoldComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
