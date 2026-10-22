import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PendingpickupComponent } from './pendingpickup.component';

describe('PendingpickupComponent', () => {
  let component: PendingpickupComponent;
  let fixture: ComponentFixture<PendingpickupComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PendingpickupComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PendingpickupComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
