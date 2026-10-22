import { ComponentFixture, TestBed } from '@angular/core/testing';

import { CreditrecoverylistComponent } from './creditrecoverylist.component';

describe('CreditrecoverylistComponent', () => {
  let component: CreditrecoverylistComponent;
  let fixture: ComponentFixture<CreditrecoverylistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ CreditrecoverylistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(CreditrecoverylistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
