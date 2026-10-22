import { ComponentFixture, TestBed } from '@angular/core/testing';

import { VoucherPopupComponent } from './voucher-popup.component';

describe('VoucherPopupComponent', () => {
  let component: VoucherPopupComponent;
  let fixture: ComponentFixture<VoucherPopupComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ VoucherPopupComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(VoucherPopupComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
