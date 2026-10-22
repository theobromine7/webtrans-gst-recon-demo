import { ComponentFixture, TestBed } from '@angular/core/testing';

import { AuxiliaryBillEntryComponent } from './auxiliary-bill-entry.component';

describe('AuxiliaryBillEntryComponent', () => {
  let component: AuxiliaryBillEntryComponent;
  let fixture: ComponentFixture<AuxiliaryBillEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ AuxiliaryBillEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(AuxiliaryBillEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
