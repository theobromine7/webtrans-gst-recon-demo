import { ComponentFixture, TestBed } from '@angular/core/testing';

import { FirstMileListComponent } from './first-mile-list.component';

describe('FirstMileListComponent', () => {
  let component: FirstMileListComponent;
  let fixture: ComponentFixture<FirstMileListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ FirstMileListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(FirstMileListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
