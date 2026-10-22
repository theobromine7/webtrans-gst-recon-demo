import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ConsignmentEntryComponent } from './consignment-entry.component';

describe('ConsignmentEntryComponent', () => {
  let component: ConsignmentEntryComponent;
  let fixture: ComponentFixture<ConsignmentEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ConsignmentEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ConsignmentEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
