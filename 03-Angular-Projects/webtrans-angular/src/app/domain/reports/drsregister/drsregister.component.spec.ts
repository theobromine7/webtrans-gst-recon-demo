import { ComponentFixture, TestBed } from '@angular/core/testing';

import { DRSRegisterComponent } from './drsregister.component';

describe('DRSRegisterComponent', () => {
  let component: DRSRegisterComponent;
  let fixture: ComponentFixture<DRSRegisterComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ DRSRegisterComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(DRSRegisterComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
