import { ComponentFixture, TestBed } from '@angular/core/testing';

import { StocktransferentryComponent } from './stocktransferentry.component';

describe('StocktransferentryComponent', () => {
  let component: StocktransferentryComponent;
  let fixture: ComponentFixture<StocktransferentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ StocktransferentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(StocktransferentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
