import { ComponentFixture, TestBed } from '@angular/core/testing';

import { GcpendingforpoduploadComponent } from './gcpendingforpodupload.component';

describe('GcpendingforpoduploadComponent', () => {
  let component: GcpendingforpoduploadComponent;
  let fixture: ComponentFixture<GcpendingforpoduploadComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ GcpendingforpoduploadComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(GcpendingforpoduploadComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
