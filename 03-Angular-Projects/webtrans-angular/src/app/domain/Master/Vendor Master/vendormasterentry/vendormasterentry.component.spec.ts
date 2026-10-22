import { ComponentFixture, TestBed } from '@angular/core/testing';

import { VendormasterentryComponent } from './vendormasterentry.component';

describe('VendormasterentryComponent', () => {
  let component: VendormasterentryComponent;
  let fixture: ComponentFixture<VendormasterentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ VendormasterentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(VendormasterentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
