import { ComponentFixture, TestBed } from '@angular/core/testing';

import { RouteUtilityViewlistComponent } from './route-utility-viewlist.component';

describe('RouteUtilityViewlistComponent', () => {
  let component: RouteUtilityViewlistComponent;
  let fixture: ComponentFixture<RouteUtilityViewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ RouteUtilityViewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(RouteUtilityViewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
