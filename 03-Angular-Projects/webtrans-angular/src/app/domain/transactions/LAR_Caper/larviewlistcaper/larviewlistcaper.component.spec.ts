import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LarviewlistcaperComponent } from './larviewlistcaper.component';

describe('LarviewlistcaperComponent', () => {
  let component: LarviewlistcaperComponent;
  let fixture: ComponentFixture<LarviewlistcaperComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LarviewlistcaperComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LarviewlistcaperComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
