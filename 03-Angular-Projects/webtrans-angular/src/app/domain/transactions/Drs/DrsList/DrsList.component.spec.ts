import { ComponentFixture, TestBed } from '@angular/core/testing';

import { DRSListComponent } from './drslist.component';

describe('DRSListComponent', () => {
  let component: DRSListComponent;
  let fixture: ComponentFixture<DRSListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ DRSListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(DRSListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
