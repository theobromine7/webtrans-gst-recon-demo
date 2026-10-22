import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ReasonmasterentryComponent } from './reasonmasterentry.component';

describe('ReasonmasterentryComponent', () => {
  let component: ReasonmasterentryComponent;
  let fixture: ComponentFixture<ReasonmasterentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ReasonmasterentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ReasonmasterentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
