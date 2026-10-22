import { ComponentFixture, TestBed } from '@angular/core/testing';

import { RegionEntyComponent } from './region-enty.component';

describe('RegionEntyComponent', () => {
  let component: RegionEntyComponent;
  let fixture: ComponentFixture<RegionEntyComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ RegionEntyComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(RegionEntyComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
