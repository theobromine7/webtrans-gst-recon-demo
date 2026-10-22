import { ComponentFixture, TestBed } from '@angular/core/testing';

import { BatteryEntryComponent } from './battery-entry.component';

describe('BatteryEntryComponent', () => {
  let component: BatteryEntryComponent;
  let fixture: ComponentFixture<BatteryEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ BatteryEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(BatteryEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
