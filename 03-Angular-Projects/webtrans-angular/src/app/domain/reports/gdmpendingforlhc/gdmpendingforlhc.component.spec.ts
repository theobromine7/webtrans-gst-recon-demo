import { ComponentFixture, TestBed } from '@angular/core/testing';

import { GdmpendingforlhcComponent } from './gdmpendingforlhc.component';

describe('GdmpendingforlhcComponent', () => {
  let component: GdmpendingforlhcComponent;
  let fixture: ComponentFixture<GdmpendingforlhcComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ GdmpendingforlhcComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(GdmpendingforlhcComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
