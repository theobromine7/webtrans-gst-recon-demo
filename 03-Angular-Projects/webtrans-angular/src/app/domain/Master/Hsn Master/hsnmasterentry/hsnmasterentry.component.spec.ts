import { ComponentFixture, TestBed } from '@angular/core/testing';

import { HsnmasterentryComponent } from './hsnmasterentry.component';

describe('HsnmasterentryComponent', () => {
  let component: HsnmasterentryComponent;
  let fixture: ComponentFixture<HsnmasterentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ HsnmasterentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(HsnmasterentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
