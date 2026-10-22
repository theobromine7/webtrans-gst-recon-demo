import { ComponentFixture, TestBed } from '@angular/core/testing';

import { DistanceviewlistComponent } from './distanceviewlist.component';

describe('DistanceviewlistComponent', () => {
  let component: DistanceviewlistComponent;
  let fixture: ComponentFixture<DistanceviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ DistanceviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(DistanceviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
