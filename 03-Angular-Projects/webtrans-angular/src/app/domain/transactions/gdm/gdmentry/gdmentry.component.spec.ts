import { ComponentFixture, TestBed } from '@angular/core/testing';

import { GdmentryComponent } from './gdmentry.component';

describe('GdmentryComponent', () => {
  let component: GdmentryComponent;
  let fixture: ComponentFixture<GdmentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ GdmentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(GdmentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
