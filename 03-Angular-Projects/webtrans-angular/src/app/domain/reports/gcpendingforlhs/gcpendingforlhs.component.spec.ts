import { ComponentFixture, TestBed } from '@angular/core/testing';

import { GcpendingforlhsComponent } from './gcpendingforlhs.component';

describe('GcpendingforlhsComponent', () => {
  let component: GcpendingforlhsComponent;
  let fixture: ComponentFixture<GcpendingforlhsComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ GcpendingforlhsComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(GcpendingforlhsComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
