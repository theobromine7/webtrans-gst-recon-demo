import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ParkDispatchComponent } from './park-dispatch.component';

describe('ParkDispatchComponent', () => {
  let component: ParkDispatchComponent;
  let fixture: ComponentFixture<ParkDispatchComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ParkDispatchComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ParkDispatchComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
