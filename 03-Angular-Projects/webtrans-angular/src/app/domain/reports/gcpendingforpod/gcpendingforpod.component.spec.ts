import { ComponentFixture, TestBed } from '@angular/core/testing';

import { GcpendingforpodComponent } from './gcpendingforpod.component';

describe('GcpendingforpodComponent', () => {
  let component: GcpendingforpodComponent;
  let fixture: ComponentFixture<GcpendingforpodComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ GcpendingforpodComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(GcpendingforpodComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
