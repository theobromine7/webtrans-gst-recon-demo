import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TopaypaidpendingcustomComponent } from './topaypaidpendingcustom.component';

describe('TopaypaidpendingcustomComponent', () => {
  let component: TopaypaidpendingcustomComponent;
  let fixture: ComponentFixture<TopaypaidpendingcustomComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TopaypaidpendingcustomComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TopaypaidpendingcustomComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
