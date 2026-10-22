import { ComponentFixture, TestBed } from '@angular/core/testing';

import { BillsubmissionlistComponent } from './billsubmissionlist.component';

describe('BillsubmissionlistComponent', () => {
  let component: BillsubmissionlistComponent;
  let fixture: ComponentFixture<BillsubmissionlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ BillsubmissionlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(BillsubmissionlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
