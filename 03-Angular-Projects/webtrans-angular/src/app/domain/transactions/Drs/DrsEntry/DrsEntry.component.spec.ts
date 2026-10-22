import { ComponentFixture, TestBed } from '@angular/core/testing';

import { DRSComponent } from './drs.component';

describe('DRSComponent', () => {
  let component: DRSComponent;
  let fixture: ComponentFixture<DRSComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ DRSComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(DRSComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
