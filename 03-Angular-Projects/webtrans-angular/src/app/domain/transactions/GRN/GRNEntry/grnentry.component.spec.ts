import { ComponentFixture, TestBed } from '@angular/core/testing';

import { GRNentryComponent } from './grnentry.component';

describe('GRNentryComponent', () => {
  let component: GRNentryComponent;
  let fixture: ComponentFixture<GRNentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ GRNentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(GRNentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
