import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LedgerbookComponent } from './ledgerbook.component';

describe('LedgerbookComponent', () => {
  let component: LedgerbookComponent;
  let fixture: ComponentFixture<LedgerbookComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LedgerbookComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LedgerbookComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
