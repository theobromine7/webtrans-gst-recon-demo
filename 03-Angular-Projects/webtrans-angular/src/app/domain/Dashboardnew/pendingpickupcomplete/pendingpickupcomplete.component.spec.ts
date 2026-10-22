import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PendingpickupcompleteComponent } from './pendingpickupcomplete.component';

describe('PendingpickupcompleteComponent', () => {
  let component: PendingpickupcompleteComponent;
  let fixture: ComponentFixture<PendingpickupcompleteComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PendingpickupcompleteComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PendingpickupcompleteComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
