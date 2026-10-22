import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PartRequisitionListComponent } from './part-requisition-list.component';

describe('PartRequisitionListComponent', () => {
  let component: PartRequisitionListComponent;
  let fixture: ComponentFixture<PartRequisitionListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PartRequisitionListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PartRequisitionListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
