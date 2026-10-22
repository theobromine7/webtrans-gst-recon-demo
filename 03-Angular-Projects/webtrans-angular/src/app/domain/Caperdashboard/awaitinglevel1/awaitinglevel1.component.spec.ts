import { ComponentFixture, TestBed } from '@angular/core/testing';

import { Awaitinglevel1Component } from './awaitinglevel1.component';

describe('Awaitinglevel1Component', () => {
  let component: Awaitinglevel1Component;
  let fixture: ComponentFixture<Awaitinglevel1Component>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ Awaitinglevel1Component ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(Awaitinglevel1Component);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
