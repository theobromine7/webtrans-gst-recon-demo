import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TranshipmentRouteListComponent } from './transhipment-route-list.component';

describe('TranshipmentRouteListComponent', () => {
  let component: TranshipmentRouteListComponent;
  let fixture: ComponentFixture<TranshipmentRouteListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TranshipmentRouteListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TranshipmentRouteListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
