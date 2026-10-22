import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PendingtripComponent } from './pendingtrip.component';

describe('PendingtripComponent', () => {
  let component: PendingtripComponent;
  let fixture: ComponentFixture<PendingtripComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PendingtripComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PendingtripComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
