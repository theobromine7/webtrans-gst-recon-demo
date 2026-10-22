import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LhsprintComponent } from './lhsprint.component';

describe('LhsprintComponent', () => {
  let component: LhsprintComponent;
  let fixture: ComponentFixture<LhsprintComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LhsprintComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LhsprintComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
