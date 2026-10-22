import { ComponentFixture, TestBed } from '@angular/core/testing';

import { FirstMileEntryComponent } from './first-mile-entry.component';

describe('FirstMileEntryComponent', () => {
  let component: FirstMileEntryComponent;
  let fixture: ComponentFixture<FirstMileEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ FirstMileEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(FirstMileEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
