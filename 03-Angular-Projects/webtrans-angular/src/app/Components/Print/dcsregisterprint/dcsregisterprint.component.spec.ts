import { ComponentFixture, TestBed } from '@angular/core/testing';

import { DcsregisterprintComponent } from './dcsregisterprint.component';

describe('DcsregisterprintComponent', () => {
  let component: DcsregisterprintComponent;
  let fixture: ComponentFixture<DcsregisterprintComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ DcsregisterprintComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(DcsregisterprintComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
