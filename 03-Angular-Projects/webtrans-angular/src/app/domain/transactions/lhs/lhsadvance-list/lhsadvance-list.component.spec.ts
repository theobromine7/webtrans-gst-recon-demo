import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LhsadvanceListComponent } from './lhsadvance-list.component';

describe('LhsadvanceListComponent', () => {
  let component: LhsadvanceListComponent;
  let fixture: ComponentFixture<LhsadvanceListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LhsadvanceListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LhsadvanceListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
