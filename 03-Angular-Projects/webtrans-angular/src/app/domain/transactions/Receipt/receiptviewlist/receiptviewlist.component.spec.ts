import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ReceiptviewlistComponent } from './receiptviewlist.component';

describe('ReceiptviewlistComponent', () => {
  let component: ReceiptviewlistComponent;
  let fixture: ComponentFixture<ReceiptviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ReceiptviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ReceiptviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
