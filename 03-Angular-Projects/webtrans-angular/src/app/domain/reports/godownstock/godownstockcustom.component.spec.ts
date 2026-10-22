import { ComponentFixture, TestBed } from '@angular/core/testing';

import { GodownstockcustomComponent } from './godownstockcustom.component';

describe('GodownstockcustomComponent', () => {
  let component: GodownstockcustomComponent;
  let fixture: ComponentFixture<GodownstockcustomComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ GodownstockcustomComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(GodownstockcustomComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
