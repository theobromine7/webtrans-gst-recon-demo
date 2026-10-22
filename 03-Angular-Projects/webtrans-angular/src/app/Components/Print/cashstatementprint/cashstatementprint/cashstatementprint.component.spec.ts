import { ComponentFixture, TestBed } from '@angular/core/testing';

import { CashstatementprintComponent } from './cashstatementprint.component';

describe('CashstatementprintComponent', () => {
  let component: CashstatementprintComponent;
  let fixture: ComponentFixture<CashstatementprintComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ CashstatementprintComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(CashstatementprintComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
