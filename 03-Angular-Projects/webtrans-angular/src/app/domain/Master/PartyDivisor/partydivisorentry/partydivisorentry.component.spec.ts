import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PartydivisorentryComponent } from './partydivisorentry.component';

describe('PartydivisorentryComponent', () => {
  let component: PartydivisorentryComponent;
  let fixture: ComponentFixture<PartydivisorentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PartydivisorentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PartydivisorentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
