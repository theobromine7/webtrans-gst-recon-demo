import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LarentrycaperComponent } from './larentrycaper.component';

describe('LarentrycaperComponent', () => {
  let component: LarentrycaperComponent;
  let fixture: ComponentFixture<LarentrycaperComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LarentrycaperComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LarentrycaperComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
