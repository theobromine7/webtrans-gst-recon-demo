import { ComponentFixture, TestBed } from '@angular/core/testing';

import { RecievableoutstandingBdComponent } from './recievableoutstanding-bd.component';

describe('RecievableoutstandingBdComponent', () => {
  let component: RecievableoutstandingBdComponent;
  let fixture: ComponentFixture<RecievableoutstandingBdComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ RecievableoutstandingBdComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(RecievableoutstandingBdComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
