import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LCMRegisterComponent } from './lcmregister.component';

describe('LCMRegisterComponent', () => {
  let component: LCMRegisterComponent;
  let fixture: ComponentFixture<LCMRegisterComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LCMRegisterComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LCMRegisterComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
