import { ComponentFixture, TestBed } from '@angular/core/testing';

import { GcPendingForlcmComponent } from './gcpendingforlcm.component';

describe('GcPendingForlcmComponent', () => {
  let component: GcPendingForlcmComponent;
  let fixture: ComponentFixture<GcPendingForlcmComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ GcPendingForlcmComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(GcPendingForlcmComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
