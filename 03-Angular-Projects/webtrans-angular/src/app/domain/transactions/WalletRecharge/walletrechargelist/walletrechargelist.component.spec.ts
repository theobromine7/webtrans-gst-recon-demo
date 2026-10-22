import { ComponentFixture, TestBed } from '@angular/core/testing';

import { WalletrechargelistComponent } from './walletrechargelist.component';

describe('WalletrechargelistComponent', () => {
  let component: WalletrechargelistComponent;
  let fixture: ComponentFixture<WalletrechargelistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ WalletrechargelistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(WalletrechargelistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
