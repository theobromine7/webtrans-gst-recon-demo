import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ChargeentryComponent } from './chargeentry.component';

describe('ChargeentryComponent', () => {
  let component: ChargeentryComponent;
  let fixture: ComponentFixture<ChargeentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ChargeentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ChargeentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
