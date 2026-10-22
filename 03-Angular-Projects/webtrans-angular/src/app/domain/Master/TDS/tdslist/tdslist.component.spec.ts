import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TdslistComponent } from './tdslist.component';

describe('TdslistComponent', () => {
  let component: TdslistComponent;
  let fixture: ComponentFixture<TdslistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TdslistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TdslistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
