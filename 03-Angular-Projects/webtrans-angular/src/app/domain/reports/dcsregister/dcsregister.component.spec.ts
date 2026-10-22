import { ComponentFixture, TestBed } from '@angular/core/testing';

import { DCSRegisterComponent } from './dcsregister.component';

describe('DCSRegisterComponent', () => {
  let component: DCSRegisterComponent;
  let fixture: ComponentFixture<DCSRegisterComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ DCSRegisterComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(DCSRegisterComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
