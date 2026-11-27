import { ComponentFixture, TestBed } from '@angular/core/testing';

import { UseracesslistComponent } from './useracesslist.component';

describe('UseracesslistComponent', () => {
  let component: UseracesslistComponent;
  let fixture: ComponentFixture<UseracesslistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ UseracesslistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(UseracesslistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
