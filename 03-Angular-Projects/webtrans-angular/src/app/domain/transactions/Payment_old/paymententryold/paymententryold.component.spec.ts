import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PaymententryoldComponent } from './paymententryold.component';

describe('PaymententryoldComponent', () => {
  let component: PaymententryoldComponent;
  let fixture: ComponentFixture<PaymententryoldComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PaymententryoldComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PaymententryoldComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
