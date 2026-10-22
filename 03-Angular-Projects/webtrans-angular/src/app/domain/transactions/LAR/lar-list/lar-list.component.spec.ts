import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LarListComponent } from './lar-list.component';

describe('LarListComponent', () => {
  let component: LarListComponent;
  let fixture: ComponentFixture<LarListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LarListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LarListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
