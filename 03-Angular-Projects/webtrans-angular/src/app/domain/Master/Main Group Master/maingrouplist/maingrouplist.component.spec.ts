import { ComponentFixture, TestBed } from '@angular/core/testing';

import { MaingrouplistComponent } from './maingrouplist.component';

describe('MaingrouplistComponent', () => {
  let component: MaingrouplistComponent;
  let fixture: ComponentFixture<MaingrouplistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ MaingrouplistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(MaingrouplistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
