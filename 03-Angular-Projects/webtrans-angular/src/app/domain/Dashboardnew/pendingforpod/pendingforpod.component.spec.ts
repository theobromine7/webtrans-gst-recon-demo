import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PendingforpodComponent } from './pendingforpod.component';

describe('PendingforpodComponent', () => {
  let component: PendingforpodComponent;
  let fixture: ComponentFixture<PendingforpodComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PendingforpodComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PendingforpodComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
