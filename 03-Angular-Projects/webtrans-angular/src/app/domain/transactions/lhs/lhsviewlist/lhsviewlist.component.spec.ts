import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LhsviewlistComponent } from './lhsviewlist.component';

describe('LhsviewlistComponent', () => {
  let component: LhsviewlistComponent;
  let fixture: ComponentFixture<LhsviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LhsviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LhsviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
