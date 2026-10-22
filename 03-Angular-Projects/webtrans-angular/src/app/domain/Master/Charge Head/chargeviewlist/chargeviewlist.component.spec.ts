import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ChargeviewlistComponent } from './chargeviewlist.component';

describe('ChargeviewlistComponent', () => {
  let component: ChargeviewlistComponent;
  let fixture: ComponentFixture<ChargeviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ChargeviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ChargeviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
