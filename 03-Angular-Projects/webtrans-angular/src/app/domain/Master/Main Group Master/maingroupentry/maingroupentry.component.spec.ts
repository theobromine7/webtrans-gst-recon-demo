import { ComponentFixture, TestBed } from '@angular/core/testing';

import { MaingroupentryComponent } from './maingroupentry.component';

describe('MaingroupentryComponent', () => {
  let component: MaingroupentryComponent;
  let fixture: ComponentFixture<MaingroupentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ MaingroupentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(MaingroupentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
