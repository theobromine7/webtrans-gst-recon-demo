import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PendingfordeliveryComponent } from './pendingfordelivery.component';

describe('PendingfordeliveryComponent', () => {
  let component: PendingfordeliveryComponent;
  let fixture: ComponentFixture<PendingfordeliveryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PendingfordeliveryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PendingfordeliveryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
