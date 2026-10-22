import { ComponentFixture, TestBed } from '@angular/core/testing';

import { BillreceivinglistComponent } from './billreceivinglist.component';

describe('BillreceivinglistComponent', () => {
  let component: BillreceivinglistComponent;
  let fixture: ComponentFixture<BillreceivinglistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ BillreceivinglistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(BillreceivinglistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
