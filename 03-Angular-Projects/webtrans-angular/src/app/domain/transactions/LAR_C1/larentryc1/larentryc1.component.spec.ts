import { ComponentFixture, TestBed } from '@angular/core/testing';

import { Larentryc1Component } from './larentryc1.component';

describe('Larentryc1Component', () => {
  let component: Larentryc1Component;
  let fixture: ComponentFixture<Larentryc1Component>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ Larentryc1Component ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(Larentryc1Component);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
