import { ComponentFixture, TestBed } from '@angular/core/testing';

import { OutstandingreceivableComponent } from './outstandingreceivable.component';

describe('OutstandingreceivableComponent', () => {
  let component: OutstandingreceivableComponent;
  let fixture: ComponentFixture<OutstandingreceivableComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ OutstandingreceivableComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(OutstandingreceivableComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
