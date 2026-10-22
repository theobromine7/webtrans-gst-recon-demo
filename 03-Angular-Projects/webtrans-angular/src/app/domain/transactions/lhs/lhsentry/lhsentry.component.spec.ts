import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LhsentryComponent } from './lhsentry.component';

describe('LhsentryComponent', () => {
  let component: LhsentryComponent;
  let fixture: ComponentFixture<LhsentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LhsentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LhsentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
