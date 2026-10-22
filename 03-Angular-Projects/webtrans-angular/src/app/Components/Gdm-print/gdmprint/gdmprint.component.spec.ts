import { ComponentFixture, TestBed } from '@angular/core/testing';

import { GdmprintComponent } from './gdmprint.component';

describe('GdmprintComponent', () => {
  let component: GdmprintComponent;
  let fixture: ComponentFixture<GdmprintComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ GdmprintComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(GdmprintComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
