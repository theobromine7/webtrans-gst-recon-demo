import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LocalRouteListComponent } from './local-route-list.component';

describe('LocalRouteListComponent', () => {
  let component: LocalRouteListComponent;
  let fixture: ComponentFixture<LocalRouteListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LocalRouteListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LocalRouteListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
