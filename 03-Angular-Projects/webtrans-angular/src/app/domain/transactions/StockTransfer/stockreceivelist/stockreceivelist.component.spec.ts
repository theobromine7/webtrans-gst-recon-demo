import { ComponentFixture, TestBed } from '@angular/core/testing';

import { StockreceivelistComponent } from './stockreceivelist.component';

describe('StockreceivelistComponent', () => {
  let component: StockreceivelistComponent;
  let fixture: ComponentFixture<StockreceivelistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ StockreceivelistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(StockreceivelistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
