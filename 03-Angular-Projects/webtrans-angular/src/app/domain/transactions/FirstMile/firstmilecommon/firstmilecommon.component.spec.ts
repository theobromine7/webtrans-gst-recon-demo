import { ComponentFixture, TestBed } from '@angular/core/testing';

import { FirstmilecommonComponent } from './firstmilecommon.component';

describe('FirstmilecommonComponent', () => {
  let component: FirstmilecommonComponent;
  let fixture: ComponentFixture<FirstmilecommonComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ FirstmilecommonComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(FirstmilecommonComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
