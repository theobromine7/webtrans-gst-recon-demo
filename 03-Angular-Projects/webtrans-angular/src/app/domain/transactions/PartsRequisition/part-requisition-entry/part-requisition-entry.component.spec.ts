import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PartRequisitionEntryComponent } from './part-requisition-entry.component';

describe('PartRequisitionEntryComponent', () => {
  let component: PartRequisitionEntryComponent;
  let fixture: ComponentFixture<PartRequisitionEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PartRequisitionEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PartRequisitionEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
