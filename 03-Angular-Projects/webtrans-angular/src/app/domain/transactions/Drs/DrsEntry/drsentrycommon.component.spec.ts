import { ComponentFixture, TestBed } from '@angular/core/testing';

import { DrsentrycommonComponent } from './drsentrycommon.component';

describe('DrsentrycommonComponent', () => {
  let component: DrsentrycommonComponent;
  let fixture: ComponentFixture<DrsentrycommonComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ DrsentrycommonComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(DrsentrycommonComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
