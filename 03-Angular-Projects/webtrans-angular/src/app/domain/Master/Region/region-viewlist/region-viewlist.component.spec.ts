import { ComponentFixture, TestBed } from '@angular/core/testing';

import { RegionViewlistComponent } from './region-viewlist.component';

describe('RegionViewlistComponent', () => {
  let component: RegionViewlistComponent;
  let fixture: ComponentFixture<RegionViewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ RegionViewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(RegionViewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
