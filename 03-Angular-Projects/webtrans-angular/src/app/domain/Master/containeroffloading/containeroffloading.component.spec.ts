import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ContaineroffloadingComponent } from './containeroffloading.component';

describe('ContaineroffloadingComponent', () => {
  let component: ContaineroffloadingComponent;
  let fixture: ComponentFixture<ContaineroffloadingComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ContaineroffloadingComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ContaineroffloadingComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
