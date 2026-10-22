import { ComponentFixture, TestBed } from '@angular/core/testing';

import { StocktransferviewlistComponent } from './stocktransferviewlist.component';

describe('StocktransferviewlistComponent', () => {
  let component: StocktransferviewlistComponent;
  let fixture: ComponentFixture<StocktransferviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ StocktransferviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(StocktransferviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
