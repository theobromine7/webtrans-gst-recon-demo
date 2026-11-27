import { ComponentFixture, TestBed } from '@angular/core/testing';

import { UseracesssentryComponent } from './useracesssentry.component';

describe('UseracesssentryComponent', () => {
  let component: UseracesssentryComponent;
  let fixture: ComponentFixture<UseracesssentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ UseracesssentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(UseracesssentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
