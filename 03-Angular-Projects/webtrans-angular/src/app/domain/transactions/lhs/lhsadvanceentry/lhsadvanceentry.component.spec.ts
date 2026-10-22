import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LhsadvanceentryComponent } from './lhsadvanceentry.component';

describe('LhsadvanceentryComponent', () => {
  let component: LhsadvanceentryComponent;
  let fixture: ComponentFixture<LhsadvanceentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LhsadvanceentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LhsadvanceentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
