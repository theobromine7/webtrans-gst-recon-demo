import { ComponentFixture, TestBed } from '@angular/core/testing';

import { AppvariableviewlistComponent } from './appvariableviewlist.component';

describe('AppvariableviewlistComponent', () => {
  let component: AppvariableviewlistComponent;
  let fixture: ComponentFixture<AppvariableviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ AppvariableviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(AppvariableviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
