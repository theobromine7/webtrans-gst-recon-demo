import { ComponentFixture, TestBed } from '@angular/core/testing';

import { Larviewlistc1Component } from './larviewlistc1.component';

describe('Larviewlistc1Component', () => {
  let component: Larviewlistc1Component;
  let fixture: ComponentFixture<Larviewlistc1Component>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ Larviewlistc1Component ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(Larviewlistc1Component);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
