import { ComponentFixture, TestBed } from '@angular/core/testing';

import { BillforwardinglistComponent } from './billforwardinglist.component';

describe('BillforwardinglistComponent', () => {
  let component: BillforwardinglistComponent;
  let fixture: ComponentFixture<BillforwardinglistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ BillforwardinglistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(BillforwardinglistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
