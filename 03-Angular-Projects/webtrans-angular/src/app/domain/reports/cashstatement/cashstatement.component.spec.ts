import { ComponentFixture, TestBed } from '@angular/core/testing';

import { CashStatementComponent } from './cashstatement.component';

describe('CashStatementComponent', () => {
  let component: CashStatementComponent;
  let fixture: ComponentFixture<CashStatementComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ CashStatementComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(CashStatementComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
