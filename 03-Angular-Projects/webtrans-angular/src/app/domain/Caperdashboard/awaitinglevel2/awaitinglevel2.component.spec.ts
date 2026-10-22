import { ComponentFixture, TestBed } from '@angular/core/testing';

import { Awaitinglevel2Component } from './awaitinglevel2.component';

describe('Awaitinglevel2Component', () => {
  let component: Awaitinglevel2Component;
  let fixture: ComponentFixture<Awaitinglevel2Component>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ Awaitinglevel2Component ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(Awaitinglevel2Component);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
