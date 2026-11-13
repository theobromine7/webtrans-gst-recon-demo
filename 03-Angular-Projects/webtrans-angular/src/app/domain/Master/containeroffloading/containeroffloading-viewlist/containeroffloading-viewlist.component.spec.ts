import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ContaineroffloadingViewlistComponent } from './containeroffloading-viewlist.component';

describe('ContaineroffloadingViewlistComponent', () => {
  let component: ContaineroffloadingViewlistComponent;
  let fixture: ComponentFixture<ContaineroffloadingViewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ContaineroffloadingViewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ContaineroffloadingViewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
