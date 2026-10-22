import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PendingforarrivalComponent } from './pendingforarrival.component';

describe('PendingforarrivalComponent', () => {
  let component: PendingforarrivalComponent;
  let fixture: ComponentFixture<PendingforarrivalComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PendingforarrivalComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PendingforarrivalComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
