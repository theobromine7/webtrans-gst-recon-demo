import { ComponentFixture, TestBed } from '@angular/core/testing';

import { GodownstockComponent } from './godownstock.component';

describe('GodownstockComponent', () => {
  let component: GodownstockComponent;
  let fixture: ComponentFixture<GodownstockComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ GodownstockComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(GodownstockComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
