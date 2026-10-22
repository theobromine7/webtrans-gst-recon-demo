import { ComponentFixture, TestBed } from '@angular/core/testing';

import { Returnl1Component } from './returnl1.component';

describe('Returnl1Component', () => {
  let component: Returnl1Component;
  let fixture: ComponentFixture<Returnl1Component>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ Returnl1Component ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(Returnl1Component);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
