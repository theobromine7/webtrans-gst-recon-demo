import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TopaypaidpendingComponent } from './topaypaidpending.component';

describe('TopaypaidpendingComponent', () => {
  let component: TopaypaidpendingComponent;
  let fixture: ComponentFixture<TopaypaidpendingComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TopaypaidpendingComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TopaypaidpendingComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
