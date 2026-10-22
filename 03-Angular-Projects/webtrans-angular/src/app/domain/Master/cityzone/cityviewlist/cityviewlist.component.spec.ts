import { ComponentFixture, TestBed } from '@angular/core/testing';

import { CityviewlistComponent } from './cityviewlist.component';

describe('CityviewlistComponent', () => {
  let component: CityviewlistComponent;
  let fixture: ComponentFixture<CityviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ CityviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(CityviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
