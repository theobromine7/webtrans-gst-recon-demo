import { ComponentFixture, TestBed } from '@angular/core/testing';

import { VehicalTypeEntryComponent } from './vehical-type-entry.component';

describe('VehicalTypeEntryComponent', () => {
  let component: VehicalTypeEntryComponent;
  let fixture: ComponentFixture<VehicalTypeEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ VehicalTypeEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(VehicalTypeEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
