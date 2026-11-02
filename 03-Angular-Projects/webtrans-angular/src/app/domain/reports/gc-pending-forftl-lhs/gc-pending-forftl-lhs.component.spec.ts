import { ComponentFixture, TestBed } from '@angular/core/testing';

import { GcPendingForftlLhsComponent } from './gc-pending-forftl-lhs.component';

describe('GcPendingForftlLhsComponent', () => {
  let component: GcPendingForftlLhsComponent;
  let fixture: ComponentFixture<GcPendingForftlLhsComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ GcPendingForftlLhsComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(GcPendingForftlLhsComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
