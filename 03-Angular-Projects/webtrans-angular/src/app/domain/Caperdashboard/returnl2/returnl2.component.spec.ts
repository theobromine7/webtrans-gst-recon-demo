import { ComponentFixture, TestBed } from '@angular/core/testing';

import { Returnl2Component } from './returnl2.component';

describe('Returnl2Component', () => {
  let component: Returnl2Component;
  let fixture: ComponentFixture<Returnl2Component>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ Returnl2Component ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(Returnl2Component);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
