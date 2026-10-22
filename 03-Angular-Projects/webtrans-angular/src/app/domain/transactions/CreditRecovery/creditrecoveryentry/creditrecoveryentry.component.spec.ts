import { ComponentFixture, TestBed } from '@angular/core/testing';

import { CreditrecoveryentryComponent } from './creditrecoveryentry.component';

describe('CreditrecoveryentryComponent', () => {
  let component: CreditrecoveryentryComponent;
  let fixture: ComponentFixture<CreditrecoveryentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ CreditrecoveryentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(CreditrecoveryentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
