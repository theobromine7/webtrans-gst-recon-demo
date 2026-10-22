import { ComponentFixture, TestBed } from '@angular/core/testing';

import { AdditionalChargesEntryComponent } from './additional-charges-entry.component';

describe('AdditionalChargesEntryComponent', () => {
  let component: AdditionalChargesEntryComponent;
  let fixture: ComponentFixture<AdditionalChargesEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ AdditionalChargesEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(AdditionalChargesEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
